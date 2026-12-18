import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { claimFromTransaction, preferClaim } from '@/lib/apple/claim';
import { entitlementFromRecord, type BillingRecord } from '@/lib/billing';

const now = new Date('2026-12-15T12:00:00Z');
const future = new Date('2027-01-15T12:00:00Z');
const past = new Date('2026-11-15T12:00:00Z');

function record(overrides: Partial<BillingRecord> = {}): BillingRecord {
  return {
    plan: 'free',
    subscriptionStatus: null,
    currentPeriodEnd: null,
    cancelAtPeriodEnd: false,
    appleProductId: null,
    appleExpiresAt: null,
    appleRevokedAt: null,
    ...overrides,
  };
}

describe('one Pro plan', () => {
  it('unlocks the app from an active website subscription', () => {
    const result = entitlementFromRecord(
      record({ plan: 'pro', subscriptionStatus: 'active' }),
      now
    );
    expect(result.isPro).toBe(true);
    expect(result.billing).toBe('website');
  });

  it('does not treat a past-due website payment as Pro', () => {
    const result = entitlementFromRecord(
      record({ plan: 'free', subscriptionStatus: 'past_due' }),
      now
    );
    expect(result.isPro).toBe(false);
    expect(result.billing).toBe('none');
  });

  it('unlocks the website from an unexpired App Store subscription', () => {
    const result = entitlementFromRecord(
      record({
        appleProductId: 'com.snapshark.ios.pro.monthly',
        appleExpiresAt: future,
      }),
      now
    );
    expect(result.isPro).toBe(true);
    expect(result.billing).toBe('apple');
  });

  it('keeps both payments visible and does not cancel either', () => {
    const result = entitlementFromRecord(
      record({
        plan: 'pro',
        subscriptionStatus: 'active',
        cancelAtPeriodEnd: false,
        appleProductId: 'com.snapshark.ios.pro.monthly',
        appleExpiresAt: future,
      }),
      now
    );
    expect(result.isPro).toBe(true);
    expect(result.billing).toBe('both');
    expect(result.cancelAtPeriodEnd).toBe(false);
  });

  it('ends Apple Pro when the renewal date has passed or Apple revoked it', () => {
    const expired = entitlementFromRecord(
      record({
        appleProductId: 'com.snapshark.ios.pro.monthly',
        appleExpiresAt: past,
      }),
      now
    );
    const revoked = entitlementFromRecord(
      record({
        appleProductId: 'com.snapshark.ios.pro.monthly',
        appleExpiresAt: future,
        appleRevokedAt: now,
      }),
      now
    );
    expect(expired.isPro).toBe(false);
    expect(revoked.isPro).toBe(false);
  });
});

describe('App Store transaction claim', () => {
  it('accepts a verified SnapShark Pro transaction', () => {
    const claim = claimFromTransaction({
      bundleId: 'com.snapshark.ios',
      productId: 'com.snapshark.ios.pro.monthly',
      originalTransactionId: '1000001',
      expiresDate: future.getTime(),
      environment: 'Production',
    });
    expect(claim.originalTransactionId).toBe('1000001');
    expect(claim.revokedAt).toBeNull();
  });

  it('rejects a transaction for another app or product', () => {
    expect(() =>
      claimFromTransaction({
        bundleId: 'com.example.other',
        productId: 'com.snapshark.ios.pro.monthly',
        originalTransactionId: '1000001',
        expiresDate: future.getTime(),
      })
    ).toThrow(/not for SnapShark/);
    expect(() =>
      claimFromTransaction({
        bundleId: 'com.snapshark.ios',
        productId: 'com.snapshark.ios.tip',
        originalTransactionId: '1000001',
        expiresDate: future.getTime(),
      })
    ).toThrow(/not SnapShark Pro/);
  });

  it('keeps the live subscription when a revoked one is also present', () => {
    const revoked = claimFromTransaction({
      bundleId: 'com.snapshark.ios',
      productId: 'com.snapshark.ios.pro.monthly',
      originalTransactionId: 'old',
      expiresDate: future.getTime(),
      revocationDate: now.getTime(),
    });
    const live = claimFromTransaction({
      bundleId: 'com.snapshark.ios',
      productId: 'com.snapshark.ios.pro.monthly',
      originalTransactionId: 'current',
      expiresDate: future.getTime(),
    });
    expect(preferClaim(revoked, live).originalTransactionId).toBe('current');
    expect(preferClaim(live, revoked).originalTransactionId).toBe('current');
  });
});

describe('Apple root certificates', () => {
  it('ships the public roots used to check StoreKit signatures', () => {
    for (const name of [
      'AppleRootCA-G3.cer',
      'AppleRootCA-G2.cer',
      'AppleIncRootCertificate.cer',
    ]) {
      const bytes = readFileSync(join(process.cwd(), 'src/lib/apple/certs', name));
      expect(bytes[0]).toBe(0x30);
      expect(bytes.length).toBeGreaterThan(200);
    }
  });
});
