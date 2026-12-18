import { isAppleProProduct, APPLE_BUNDLE_ID } from './products';

export type AppleSubscriptionClaim = {
  originalTransactionId: string;
  productId: string;
  expiresAt: Date;
  revokedAt: Date | null;
  environment: string | null;
};

export class AppleSubscriptionRejected extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'AppleSubscriptionRejected';
  }
}

export class AppleSubscriptionLinkedElsewhere extends Error {
  constructor() {
    super('This App Store subscription is already on another SnapShark account.');
    this.name = 'AppleSubscriptionLinkedElsewhere';
  }
}

type SignedTransactionFields = {
  bundleId?: string;
  productId?: string;
  originalTransactionId?: string;
  expiresDate?: number;
  revocationDate?: number;
  environment?: string;
};

/**
 * Turns a verified StoreKit transaction into the row we store.
 * The caller must verify the signature before this runs.
 */
export function claimFromTransaction(
  payload: SignedTransactionFields
): AppleSubscriptionClaim {
  if (payload.bundleId !== APPLE_BUNDLE_ID) {
    throw new AppleSubscriptionRejected('This subscription is not for SnapShark.');
  }
  if (!isAppleProProduct(payload.productId)) {
    throw new AppleSubscriptionRejected('This App Store product is not SnapShark Pro.');
  }
  if (!payload.originalTransactionId) {
    throw new AppleSubscriptionRejected('The App Store subscription has no transaction id.');
  }
  if (typeof payload.expiresDate !== 'number' || !Number.isFinite(payload.expiresDate)) {
    throw new AppleSubscriptionRejected('The App Store subscription has no renewal date.');
  }

  const environment =
    typeof payload.environment === 'string' ? payload.environment : null;

  return {
    originalTransactionId: payload.originalTransactionId,
    productId: payload.productId as string,
    expiresAt: new Date(payload.expiresDate),
    revokedAt:
      typeof payload.revocationDate === 'number' && Number.isFinite(payload.revocationDate)
        ? new Date(payload.revocationDate)
        : null,
    environment,
  };
}

/** Prefer a live subscription over a revoked or older one. */
export function preferClaim(
  current: AppleSubscriptionClaim | null,
  next: AppleSubscriptionClaim
): AppleSubscriptionClaim {
  if (!current) return next;
  const nextLive = next.revokedAt == null;
  const currentLive = current.revokedAt == null;
  if (nextLive && !currentLive) return next;
  if (!nextLive && currentLive) return current;
  return next.expiresAt.getTime() >= current.expiresAt.getTime() ? next : current;
}
