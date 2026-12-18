const PRO_STATUSES = ['active', 'trialing'] as const;

/**
 * Stripe statuses that grant Pro. `past_due` does not: access stops when
 * payment stops working.
 */
export function isProStatus(status?: string | null): boolean {
  return (
    typeof status === 'string' &&
    (PRO_STATUSES as readonly string[]).includes(status)
  );
}
