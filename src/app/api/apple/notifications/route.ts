import { NextRequest, NextResponse } from 'next/server';
import {
  VerificationException,
  verifySignedNotification,
  verifySignedTransaction,
} from '@/lib/apple/verify';
import { AppleSubscriptionRejected, claimFromTransaction } from '@/lib/apple/claim';
import { updateLinkedAppleSubscription } from '@/lib/apple/save';

export const runtime = 'nodejs';

/**
 * App Store Server Notifications V2.
 * Apple posts a signed payload when a subscription renews, expires, or is refunded.
 * No Clerk session is involved. A payload that fails Apple's signature is rejected.
 */
export async function POST(req: NextRequest) {
  let signedPayload: unknown;
  try {
    const body = await req.json();
    signedPayload = body?.signedPayload;
  } catch {
    return NextResponse.json({ error: 'Invalid payload' }, { status: 400 });
  }

  if (typeof signedPayload !== 'string' || signedPayload.length === 0 || signedPayload.length > 100_000) {
    return NextResponse.json({ error: 'Invalid payload' }, { status: 400 });
  }

  let signedTransaction: string | undefined;
  try {
    const notification = await verifySignedNotification(signedPayload);
    signedTransaction = notification.data?.signedTransactionInfo;
  } catch (error) {
    if (error instanceof VerificationException) {
      console.error('[apple] notification rejected', error.status);
    } else {
      console.error('[apple] notification rejected');
    }
    return NextResponse.json({ error: 'Unverified' }, { status: 401 });
  }

  if (!signedTransaction) {
    return NextResponse.json({ ok: true });
  }

  try {
    const transaction = await verifySignedTransaction(signedTransaction);
    const claim = claimFromTransaction(transaction);
    await updateLinkedAppleSubscription(claim);
  } catch (error) {
    if (error instanceof AppleSubscriptionRejected) {
      return NextResponse.json({ ok: true });
    }
    console.error('[apple] notification update failed');
    return NextResponse.json({ error: 'Retry' }, { status: 500 });
  }

  return NextResponse.json({ ok: true });
}
