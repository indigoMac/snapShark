import { auth } from '@clerk/nextjs/server';
import { prisma } from './db';
import {
  entitlementFromRecord,
  FREE_ENTITLEMENTS,
  type Entitlements,
} from './billing';

export type { Entitlements, ProBilling } from './billing';
export { FREE_ENTITLEMENTS };

/**
 * Resolves what the signed-in user is entitled to, from our own database rather
 * than from client-supplied state or auth-provider metadata.
 * Pro is true when the website subscription is active or the App Store
 * subscription is still paid.
 */
export async function getEntitlements(): Promise<Entitlements> {
  const { userId } = await auth();
  if (!userId) return FREE_ENTITLEMENTS;

  const user = await prisma.user.findUnique({
    where: { clerkUserId: userId },
    select: {
      plan: true,
      subscriptionStatus: true,
      currentPeriodEnd: true,
      cancelAtPeriodEnd: true,
      appleProductId: true,
      appleExpiresAt: true,
      appleRevokedAt: true,
    },
  });

  return entitlementFromRecord(user);
}

/**
 * Guard for routes that may only be used by Pro subscribers.
 * Throws an error carrying an HTTP status, matching `requireDbUser`.
 */
export async function requirePro(): Promise<Entitlements> {
  const entitlements = await getEntitlements();
  if (!entitlements.isPro) {
    throw Object.assign(new Error('Pro subscription required'), {
      status: 403,
    });
  }
  return entitlements;
}
