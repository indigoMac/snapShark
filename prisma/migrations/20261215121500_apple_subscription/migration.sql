-- App Store subscription on the same account as the website plan.
ALTER TABLE "User" ADD COLUMN "appleOriginalTransactionId" TEXT;
ALTER TABLE "User" ADD COLUMN "appleProductId" TEXT;
ALTER TABLE "User" ADD COLUMN "appleExpiresAt" TIMESTAMP(3);
ALTER TABLE "User" ADD COLUMN "appleRevokedAt" TIMESTAMP(3);
ALTER TABLE "User" ADD COLUMN "appleEnvironment" TEXT;

CREATE UNIQUE INDEX "User_appleOriginalTransactionId_key" ON "User"("appleOriginalTransactionId");
