import { NextRequest, NextResponse } from 'next/server';
import { auth } from '@clerk/nextjs/server';
import { VerificationException, verifySignedTransaction } from '@/lib/apple/verify';
import {
  AppleSubscriptionLinkedElsewhere,
  AppleSubscriptionRejected,
  claimFromTransaction,
  preferClaim,
  type AppleSubscriptionClaim,
} from '@/lib/apple/claim';
import { saveAppleSubscription } from '@/lib/apple/save';
import { getEntitlements } from '@/lib/entitlements';

export const runtime = 'nodejs';

const MAX_TRANSACTIONS = 3;
const MAX_TRANSACTION_LENGTH = 20_000;

/**
 * The signed-in iPhone app sends its StoreKit 2 transaction.
 * The server checks Apple's signature and stores it on this account.
 * This route does not start a payment.
 */
export async function POST(req: NextRequest) {
  try {
    const { userId } = await auth();
    if (!userId) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const body = await req.json().catch(() => null);
    const signedTransactions = body?.signedTransactions;
    if (!Array.isArray(signedTransactions) || signedTransactions.length > MAX_TRANSACTIONS) {
      return NextResponse.json({ error: 'Invalid subscription' }, { status: 400 });
    }
    if (
      signedTransactions.some(
        (item) => typeof item !== 'string' || item.length === 0 || item.length > MAX_TRANSACTION_LENGTH
      )
    ) {
      return NextResponse.json({ error: 'Invalid subscription' }, { status: 400 });
    }

    let claim: AppleSubscriptionClaim | null = null;
    for (const signedTransaction of signedTransactions as string[]) {
      const verified = await verifySignedTransaction(signedTransaction);
      claim = preferClaim(claim, claimFromTransaction(verified));
    }
    if (claim) {
      await saveAppleSubscription(userId, claim);
    }

    const entitlements = await getEntitlements();
    return NextResponse.json(entitlements, {
      headers: { 'Cache-Control': 'private, no-store' },
    });
  } catch (error) {
    if (error instanceof AppleSubscriptionLinkedElsewhere) {
      return NextResponse.json({ error: error.message }, { status: 409 });
    }
    if (error instanceof AppleSubscriptionRejected || error instanceof VerificationException) {
      return NextResponse.json(
        { error: 'SnapShark could not confirm this App Store subscription.' },
        { status: 400 }
      );
    }
    console.error('[apple] failed to store subscription');
    return NextResponse.json({ error: 'Server error' }, { status: 500 });
  }
}
