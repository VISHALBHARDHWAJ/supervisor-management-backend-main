-- Supervisor Management Backend schema for Supabase PostgreSQL.
-- Run once in the Supabase SQL Editor on an empty public schema.

BEGIN;

CREATE TYPE "UserRole" AS ENUM ('SUPER_ADMIN', 'SUPERVISOR', 'FIELD_STAFF');
CREATE TYPE "UserStatus" AS ENUM ('ACTIVE', 'INACTIVE');
CREATE TYPE "SiteStatus" AS ENUM ('ACTIVE', 'INACTIVE');
CREATE TYPE "AttendanceStatus" AS ENUM ('CHECKED_IN', 'CHECKED_OUT');
CREATE TYPE "VisitStatus" AS ENUM ('PENDING', 'VERIFIED', 'UNVERIFIED', 'REJECTED');
CREATE TYPE "AuditQuestionType" AS ENUM ('YES_NO', 'TEXT', 'NUMBER', 'POPUP');
CREATE TYPE "TaskStatus" AS ENUM ('SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');
CREATE TYPE "TaskPriority" AS ENUM ('LOW', 'MEDIUM', 'HIGH');
CREATE TYPE "CampaignStatus" AS ENUM ('ACTIVE', 'INACTIVE', 'COMPLETED');

CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "phone" TEXT,
    "designation" TEXT,
    "role" "UserRole" NOT NULL DEFAULT 'FIELD_STAFF',
    "status" "UserStatus" NOT NULL DEFAULT 'ACTIVE',
    "siteId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "sites" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "clientName" TEXT,
    "clientPhone" TEXT,
    "clientEmail" TEXT,
    "siteCode" TEXT NOT NULL,
    "address" TEXT,
    "city" TEXT,
    "state" TEXT,
    "pincode" TEXT,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "status" "SiteStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "sites_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "check_ins" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "siteId" TEXT NOT NULL,
    "checkInAt" TIMESTAMP(3) NOT NULL,
    "checkOutAt" TIMESTAMP(3),
    "checkInLatitude" DOUBLE PRECISION,
    "checkInLongitude" DOUBLE PRECISION,
    "checkOutLatitude" DOUBLE PRECISION,
    "checkOutLongitude" DOUBLE PRECISION,
    "distanceTravelled" DOUBLE PRECISION,
    "status" "AttendanceStatus" NOT NULL DEFAULT 'CHECKED_IN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "check_ins_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "visits" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "siteId" TEXT NOT NULL,
    "visitAt" TIMESTAMP(3) NOT NULL,
    "reportType" TEXT,
    "clientName" TEXT,
    "branch" TEXT,
    "region" TEXT,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "photoUrl" TEXT,
    "photoFileId" TEXT,
    "status" "VisitStatus" NOT NULL DEFAULT 'PENDING',
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "visits_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Campaign" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "startDate" TIMESTAMP(3),
    "endDate" TIMESTAMP(3),
    "status" "CampaignStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Campaign_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Task" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "clientEmail" TEXT,
    "status" "TaskStatus" NOT NULL DEFAULT 'SCHEDULED',
    "priority" "TaskPriority" NOT NULL DEFAULT 'MEDIUM',
    "scheduledAt" TIMESTAMP(3) NOT NULL,
    "assignedToId" TEXT NOT NULL,
    "assignedById" TEXT NOT NULL,
    "siteId" TEXT NOT NULL,
    "campaignId" TEXT,
    "completedAt" TIMESTAMP(3),
    "showInAdvance" BOOLEAN NOT NULL DEFAULT true,
    "showAfterMissed" BOOLEAN NOT NULL DEFAULT true,
    "wholeDay" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Task_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "audit_templates" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "audit_templates_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "audit_questions" (
    "id" TEXT NOT NULL,
    "templateId" TEXT NOT NULL,
    "questionNo" INTEGER NOT NULL,
    "question" TEXT NOT NULL,
    "type" "AuditQuestionType" NOT NULL DEFAULT 'YES_NO',
    "isRequired" BOOLEAN NOT NULL DEFAULT true,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "section" TEXT,
    "config" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "audit_questions_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "audit_submissions" (
    "id" TEXT NOT NULL,
    "visitId" TEXT NOT NULL,
    "templateId" TEXT NOT NULL,
    "submittedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "audit_submissions_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "audit_answers" (
    "id" TEXT NOT NULL,
    "submissionId" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "questionNo" INTEGER NOT NULL,
    "questionText" TEXT NOT NULL,
    "booleanValue" BOOLEAN,
    "textValue" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "audit_answers_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "LocationLog" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,
    "batteryLevel" INTEGER,
    "recordedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "LocationLog_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "users_email_key" ON "users"("email");
CREATE INDEX "users_role_idx" ON "users"("role");
CREATE INDEX "users_status_idx" ON "users"("status");
CREATE INDEX "users_siteId_idx" ON "users"("siteId");

CREATE UNIQUE INDEX "sites_siteCode_key" ON "sites"("siteCode");
CREATE INDEX "sites_status_idx" ON "sites"("status");
CREATE INDEX "sites_city_idx" ON "sites"("city");

CREATE INDEX "check_ins_userId_idx" ON "check_ins"("userId");
CREATE INDEX "check_ins_siteId_idx" ON "check_ins"("siteId");
CREATE INDEX "check_ins_checkInAt_idx" ON "check_ins"("checkInAt");
CREATE INDEX "check_ins_status_idx" ON "check_ins"("status");

CREATE INDEX "visits_userId_idx" ON "visits"("userId");
CREATE INDEX "visits_siteId_idx" ON "visits"("siteId");
CREATE INDEX "visits_visitAt_idx" ON "visits"("visitAt");
CREATE INDEX "visits_status_idx" ON "visits"("status");
CREATE INDEX "visits_clientName_idx" ON "visits"("clientName");

CREATE INDEX "Task_assignedToId_idx" ON "Task"("assignedToId");
CREATE INDEX "Task_siteId_idx" ON "Task"("siteId");
CREATE INDEX "Task_status_idx" ON "Task"("status");
CREATE INDEX "Task_scheduledAt_idx" ON "Task"("scheduledAt");

CREATE INDEX "audit_templates_isActive_idx" ON "audit_templates"("isActive");
CREATE INDEX "audit_questions_templateId_idx" ON "audit_questions"("templateId");
CREATE INDEX "audit_questions_questionNo_idx" ON "audit_questions"("questionNo");
CREATE INDEX "audit_questions_section_idx" ON "audit_questions"("section");
CREATE UNIQUE INDEX "audit_submissions_visitId_key" ON "audit_submissions"("visitId");
CREATE INDEX "audit_submissions_templateId_idx" ON "audit_submissions"("templateId");
CREATE INDEX "audit_submissions_submittedAt_idx" ON "audit_submissions"("submittedAt");
CREATE INDEX "audit_answers_submissionId_idx" ON "audit_answers"("submissionId");
CREATE INDEX "audit_answers_questionId_idx" ON "audit_answers"("questionId");
CREATE UNIQUE INDEX "audit_answers_submissionId_questionId_key"
    ON "audit_answers"("submissionId", "questionId");

CREATE INDEX "LocationLog_userId_idx" ON "LocationLog"("userId");
CREATE INDEX "LocationLog_recordedAt_idx" ON "LocationLog"("recordedAt");

ALTER TABLE "users"
    ADD CONSTRAINT "users_siteId_fkey"
    FOREIGN KEY ("siteId") REFERENCES "sites"("id")
    ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "check_ins"
    ADD CONSTRAINT "check_ins_userId_fkey"
    FOREIGN KEY ("userId") REFERENCES "users"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "check_ins"
    ADD CONSTRAINT "check_ins_siteId_fkey"
    FOREIGN KEY ("siteId") REFERENCES "sites"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "visits"
    ADD CONSTRAINT "visits_userId_fkey"
    FOREIGN KEY ("userId") REFERENCES "users"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "visits"
    ADD CONSTRAINT "visits_siteId_fkey"
    FOREIGN KEY ("siteId") REFERENCES "sites"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "Task"
    ADD CONSTRAINT "Task_assignedToId_fkey"
    FOREIGN KEY ("assignedToId") REFERENCES "users"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "Task"
    ADD CONSTRAINT "Task_assignedById_fkey"
    FOREIGN KEY ("assignedById") REFERENCES "users"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "Task"
    ADD CONSTRAINT "Task_siteId_fkey"
    FOREIGN KEY ("siteId") REFERENCES "sites"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "Task"
    ADD CONSTRAINT "Task_campaignId_fkey"
    FOREIGN KEY ("campaignId") REFERENCES "Campaign"("id")
    ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "audit_questions"
    ADD CONSTRAINT "audit_questions_templateId_fkey"
    FOREIGN KEY ("templateId") REFERENCES "audit_templates"("id")
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "audit_submissions"
    ADD CONSTRAINT "audit_submissions_visitId_fkey"
    FOREIGN KEY ("visitId") REFERENCES "visits"("id")
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "audit_submissions"
    ADD CONSTRAINT "audit_submissions_templateId_fkey"
    FOREIGN KEY ("templateId") REFERENCES "audit_templates"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "audit_answers"
    ADD CONSTRAINT "audit_answers_submissionId_fkey"
    FOREIGN KEY ("submissionId") REFERENCES "audit_submissions"("id")
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "audit_answers"
    ADD CONSTRAINT "audit_answers_questionId_fkey"
    FOREIGN KEY ("questionId") REFERENCES "audit_questions"("id")
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "LocationLog"
    ADD CONSTRAINT "LocationLog_userId_fkey"
    FOREIGN KEY ("userId") REFERENCES "users"("id")
    ON DELETE CASCADE ON UPDATE CASCADE;

COMMIT;
