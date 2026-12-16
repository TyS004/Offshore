-- CreateEnum
CREATE TYPE "BreakType" AS ENUM ('BEACH', 'REEF', 'POINT', 'JETTY');

-- CreateEnum
CREATE TYPE "BoardType" AS ENUM ('SHORTBOARD', 'FISH', 'FUNBOARD', 'LONGBOARD', 'FOAMIE', 'OTHER');

-- CreateTable
CREATE TABLE "User" (
    "id" SERIAL NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Spot" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,
    "breakType" "BreakType" NOT NULL DEFAULT 'BEACH',
    "idealSwellDir" INTEGER,
    "createdById" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Spot_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Board" (
    "id" SERIAL NOT NULL,
    "userId" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "type" "BoardType" NOT NULL,
    "lengthInches" INTEGER,
    "volumeLiters" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Board_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SurfSession" (
    "id" SERIAL NOT NULL,
    "userId" INTEGER NOT NULL,
    "spotId" INTEGER NOT NULL,
    "boardId" INTEGER,
    "startedAt" TIMESTAMP(3) NOT NULL,
    "durationMin" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "waveCount" INTEGER,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "SurfSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ConditionsSnapshot" (
    "id" SERIAL NOT NULL,
    "sessionId" INTEGER NOT NULL,
    "waveHeightM" DOUBLE PRECISION,
    "swellPeriodS" DOUBLE PRECISION,
    "swellDirectionDeg" INTEGER,
    "windSpeedKph" DOUBLE PRECISION,
    "windDirectionDeg" INTEGER,
    "tideHeightM" DOUBLE PRECISION,
    "fetchedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ConditionsSnapshot_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "Spot_name_key" ON "Spot"("name");

-- CreateIndex
CREATE INDEX "Board_userId_idx" ON "Board"("userId");

-- CreateIndex
CREATE INDEX "SurfSession_userId_startedAt_idx" ON "SurfSession"("userId", "startedAt");

-- CreateIndex
CREATE INDEX "SurfSession_spotId_idx" ON "SurfSession"("spotId");

-- CreateIndex
CREATE INDEX "SurfSession_boardId_idx" ON "SurfSession"("boardId");

-- CreateIndex
CREATE UNIQUE INDEX "ConditionsSnapshot_sessionId_key" ON "ConditionsSnapshot"("sessionId");

-- AddForeignKey
ALTER TABLE "Spot" ADD CONSTRAINT "Spot_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Board" ADD CONSTRAINT "Board_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SurfSession" ADD CONSTRAINT "SurfSession_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SurfSession" ADD CONSTRAINT "SurfSession_spotId_fkey" FOREIGN KEY ("spotId") REFERENCES "Spot"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SurfSession" ADD CONSTRAINT "SurfSession_boardId_fkey" FOREIGN KEY ("boardId") REFERENCES "Board"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ConditionsSnapshot" ADD CONSTRAINT "ConditionsSnapshot_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "SurfSession"("id") ON DELETE CASCADE ON UPDATE CASCADE;
