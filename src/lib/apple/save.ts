import { prisma } from '../db';
import {
  AppleSubscriptionClaim,
  AppleSubscriptionLinkedElsewhere,
} from './claim';

const appleColumns = (claim: AppleSubscriptionClaim) => ({
  appleOriginalTransactionId: claim.originalTransactionId,
  appleProductId: claim.productId,
  appleExpiresAt: claim.expiresAt,
  appleRevokedAt: claim.revokedAt,
  appleEnvironment: claim.environment,
});

/**
 * Attaches an App Store subscription to the signed-in account.
 * The same Apple transaction cannot unlock a second account.
 */
export async function saveAppleSubscription(
  clerkUserId: string,
  claim: AppleSubscriptionClaim
) {
  const existing = await prisma.user.findUnique({
    where: { appleOriginalTransactionId: claim.originalTransactionId },
    select: { clerkUserId: true },
  });
  if (existing && existing.clerkUserId !== clerkUserId) {
    throw new AppleSubscriptionLinkedElsewhere();
  }

  const data = appleColumns(claim);
  return prisma.user.upsert({
    where: { clerkUserId },
    update: data,
    create: { clerkUserId, ...data },
  });
}

/**
 * Updates a subscription Apple already linked to an account.
 * Notifications that arrive before the app signs in are ignored.
 */
export async function updateLinkedAppleSubscription(claim: AppleSubscriptionClaim) {
  const existing = await prisma.user.findUnique({
    where: { appleOriginalTransactionId: claim.originalTransactionId },
    select: { id: true },
  });
  if (!existing) return null;

  return prisma.user.update({
    where: { appleOriginalTransactionId: claim.originalTransactionId },
    data: {
      appleProductId: claim.productId,
      appleExpiresAt: claim.expiresAt,
      appleRevokedAt: claim.revokedAt,
      appleEnvironment: claim.environment,
    },
  });
}
