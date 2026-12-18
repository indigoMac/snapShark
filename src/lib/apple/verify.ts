import {
  Environment,
  SignedDataVerifier,
  VerificationException,
  VerificationStatus,
} from '@apple/app-store-server-library';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { APP_APPLE_ID, APPLE_BUNDLE_ID } from './products';

export { VerificationException };

const ROOTS = [
  'AppleRootCA-G3.cer',
  'AppleRootCA-G2.cer',
  'AppleIncRootCertificate.cer',
] as const;

const FALLBACK = new Set<VerificationStatus>([
  VerificationStatus.INVALID_ENVIRONMENT,
  VerificationStatus.INVALID_APP_IDENTIFIER,
]);

function rootCertificates(): Buffer[] {
  const dir = join(process.cwd(), 'src/lib/apple/certs');
  return ROOTS.map((name) => readFileSync(join(dir, name)));
}

let productionVerifier: SignedDataVerifier | null = null;
let sandboxVerifier: SignedDataVerifier | null = null;

function production(): SignedDataVerifier {
  productionVerifier ??= new SignedDataVerifier(
    rootCertificates(),
    true,
    Environment.PRODUCTION,
    APPLE_BUNDLE_ID,
    APP_APPLE_ID
  );
  return productionVerifier;
}

function sandbox(): SignedDataVerifier {
  sandboxVerifier ??= new SignedDataVerifier(
    rootCertificates(),
    true,
    Environment.SANDBOX,
    APPLE_BUNDLE_ID
  );
  return sandboxVerifier;
}

async function verifyInEitherEnvironment<T>(
  run: (verifier: SignedDataVerifier) => Promise<T>
): Promise<T> {
  try {
    return await run(production());
  } catch (error) {
    if (error instanceof VerificationException && FALLBACK.has(error.status)) {
      return run(sandbox());
    }
    throw error;
  }
}

export function verifySignedTransaction(signedTransaction: string) {
  return verifyInEitherEnvironment((verifier) =>
    verifier.verifyAndDecodeTransaction(signedTransaction)
  );
}

export function verifySignedNotification(signedPayload: string) {
  return verifyInEitherEnvironment((verifier) =>
    verifier.verifyAndDecodeNotification(signedPayload)
  );
}
