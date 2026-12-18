import { isAppleProProduct } from './apple/products';
import { isProStatus } from './pro-status';

export type ProBilling = 'apple' | 'website' | 'both' | 'none';

export type BillingRecord = {
  plan: string;
  subscriptionStatus: string | null;
  currentPeriodEnd: Date | null;
  cancelAtPeriodEnd: boolean;
  appleProductId: string | null;
  appleExpiresAt: Date | null;
  appleRevokedAt: Date | null;
};

export type Entitlements = {
  isPro: boolean;
  plan: string;
  billing: ProBilling;
  subscriptionStatus: string | null;
  currentPeriodEnd: string | null;
  cancelAtPeriodEnd: boolean;
};

export const FREE_ENTITLEMENTS: Entitlements = {
  isPro: false,
  plan: 'free',
  billing: 'none',
  subscriptionStatus: null,
  currentPeriodEnd: null,
  cancelAtPeriodEnd: false,
};

export function isApplePro(
  record: Pick<BillingRecord, 'appleProductId' | 'appleExpiresAt' | 'appleRevokedAt'>,
  now: Date
): boolean {
  if (!isAppleProProduct(record.appleProductId)) return false;
  if (record.appleRevokedAt) return false;
  if (!record.appleExpiresAt) return false;
  return record.appleExpiresAt.getTime() > now.getTime();
}

export function isWebsitePro(
  record: Pick<BillingRecord, 'plan' | 'subscriptionStatus'>
): boolean {
  return record.plan === 'pro' && isProStatus(record.subscriptionStatus);
}

export function proBilling(website: boolean, apple: boolean): ProBilling {
  if (website && apple) return 'both';
  if (apple) return 'apple';
  if (website) return 'website';
  return 'none';
}

/**
 * One Pro plan for the website and the iPhone app.
 * Stripe `active` or `trialing`, or an unexpired App Store subscription, is enough.
 * Neither side is cancelled because the other is paid.
 */
export function entitlementFromRecord(
  user: BillingRecord | null,
  now = new Date()
): Entitlements {
  if (!user) return FREE_ENTITLEMENTS;

  const website = isWebsitePro(user);
  const apple = isApplePro(user, now);
  const isPro = website || apple;

  return {
    isPro,
    plan: isPro ? 'pro' : 'free',
    billing: proBilling(website, apple),
    subscriptionStatus: user.subscriptionStatus,
    currentPeriodEnd: user.currentPeriodEnd?.toISOString() ?? null,
    cancelAtPeriodEnd: user.cancelAtPeriodEnd,
  };
}
