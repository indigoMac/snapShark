export const APPLE_BUNDLE_ID = 'com.snapshark.ios';

/** App Store Connect app id. Required when verifying production transactions. */
export const APP_APPLE_ID = 6841450867;

export const APPLE_PRO_PRODUCT_IDS = ['com.snapshark.ios.pro.monthly'] as const;

export function isAppleProProduct(productId: string | null | undefined): boolean {
  return (
    typeof productId === 'string' &&
    (APPLE_PRO_PRODUCT_IDS as readonly string[]).includes(productId)
  );
}
