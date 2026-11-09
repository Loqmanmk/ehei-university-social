CREATE TYPE "UserRole" AS ENUM ('STUDENT', 'PROFESSOR', 'UNIVERSITY_ADMIN');
CREATE TYPE "UserStatus" AS ENUM ('INVITED', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED');
CREATE TYPE "MembershipStatus" AS ENUM ('ACTIVE', 'ENDED');
CREATE TYPE "EnrollmentStatus" AS ENUM ('ACTIVE', 'ENDED');
CREATE TYPE "InvitationStatus" AS ENUM ('PENDING', 'ACCEPTED', 'EXPIRED', 'REVOKED');

CREATE TABLE "University" (
  "id" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'ACTIVE',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "University_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "User" (
  "id" TEXT NOT NULL,
  "universityId" TEXT NOT NULL,
  "email" TEXT NOT NULL,
  "oidcSubject" TEXT,
  "firstName" TEXT NOT NULL,
  "lastName" TEXT NOT NULL,
  "role" "UserRole" NOT NULL,
  "status" "UserStatus" NOT NULL DEFAULT 'INVITED',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Filiere" (
  "id" TEXT NOT NULL,
  "universityId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "code" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'ACTIVE',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Filiere_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "StudentFiliereMembership" (
  "id" TEXT NOT NULL,
  "studentId" TEXT NOT NULL,
  "filiereId" TEXT NOT NULL,
  "status" "MembershipStatus" NOT NULL DEFAULT 'ACTIVE',
  "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "endedAt" TIMESTAMP(3),
  "reason" TEXT,
  "validatedById" TEXT,
  CONSTRAINT "StudentFiliereMembership_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ClassGroup" (
  "id" TEXT NOT NULL,
  "filiereId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "code" TEXT NOT NULL,
  "academicYear" TEXT NOT NULL,
  "professorAdminId" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'ACTIVE',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "ClassGroup_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ClassEnrollment" (
  "id" TEXT NOT NULL,
  "classGroupId" TEXT NOT NULL,
  "studentId" TEXT NOT NULL,
  "status" "EnrollmentStatus" NOT NULL DEFAULT 'ACTIVE',
  "enrolledAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "endedAt" TIMESTAMP(3),
  CONSTRAINT "ClassEnrollment_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "AdministrativeInvitation" (
  "id" TEXT NOT NULL,
  "universityId" TEXT NOT NULL,
  "email" TEXT NOT NULL,
  "role" "UserRole" NOT NULL,
  "tokenHash" TEXT NOT NULL,
  "status" "InvitationStatus" NOT NULL DEFAULT 'PENDING',
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "acceptedAt" TIMESTAMP(3),
  "acceptedById" TEXT,
  "createdById" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AdministrativeInvitation_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "User_universityId_email_key" ON "User"("universityId", "email");
CREATE UNIQUE INDEX "User_oidcSubject_key" ON "User"("oidcSubject");
CREATE UNIQUE INDEX "Filiere_universityId_code_key" ON "Filiere"("universityId", "code");
CREATE UNIQUE INDEX "StudentFiliereMembership_studentId_filiereId_startedAt_key" ON "StudentFiliereMembership"("studentId", "filiereId", "startedAt");
CREATE UNIQUE INDEX "ClassGroup_filiereId_code_academicYear_key" ON "ClassGroup"("filiereId", "code", "academicYear");
CREATE UNIQUE INDEX "ClassEnrollment_classGroupId_studentId_key" ON "ClassEnrollment"("classGroupId", "studentId");
CREATE UNIQUE INDEX "AdministrativeInvitation_tokenHash_key" ON "AdministrativeInvitation"("tokenHash");
CREATE UNIQUE INDEX "AdministrativeInvitation_acceptedById_key" ON "AdministrativeInvitation"("acceptedById");

CREATE INDEX "User_universityId_role_status_idx" ON "User"("universityId", "role", "status");
CREATE INDEX "Filiere_universityId_status_idx" ON "Filiere"("universityId", "status");
CREATE INDEX "StudentFiliereMembership_studentId_status_idx" ON "StudentFiliereMembership"("studentId", "status");
CREATE INDEX "StudentFiliereMembership_filiereId_status_idx" ON "StudentFiliereMembership"("filiereId", "status");
CREATE INDEX "ClassGroup_professorAdminId_status_idx" ON "ClassGroup"("professorAdminId", "status");
CREATE INDEX "ClassEnrollment_studentId_status_idx" ON "ClassEnrollment"("studentId", "status");
CREATE INDEX "AdministrativeInvitation_universityId_email_status_idx" ON "AdministrativeInvitation"("universityId", "email", "status");
CREATE INDEX "AdministrativeInvitation_expiresAt_status_idx" ON "AdministrativeInvitation"("expiresAt", "status");

ALTER TABLE "User" ADD CONSTRAINT "User_universityId_fkey"
  FOREIGN KEY ("universityId") REFERENCES "University"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "Filiere" ADD CONSTRAINT "Filiere_universityId_fkey"
  FOREIGN KEY ("universityId") REFERENCES "University"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "StudentFiliereMembership" ADD CONSTRAINT "StudentFiliereMembership_studentId_fkey"
  FOREIGN KEY ("studentId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "StudentFiliereMembership" ADD CONSTRAINT "StudentFiliereMembership_filiereId_fkey"
  FOREIGN KEY ("filiereId") REFERENCES "Filiere"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "StudentFiliereMembership" ADD CONSTRAINT "StudentFiliereMembership_validatedById_fkey"
  FOREIGN KEY ("validatedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ClassGroup" ADD CONSTRAINT "ClassGroup_filiereId_fkey"
  FOREIGN KEY ("filiereId") REFERENCES "Filiere"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ClassGroup" ADD CONSTRAINT "ClassGroup_professorAdminId_fkey"
  FOREIGN KEY ("professorAdminId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ClassEnrollment" ADD CONSTRAINT "ClassEnrollment_classGroupId_fkey"
  FOREIGN KEY ("classGroupId") REFERENCES "ClassGroup"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ClassEnrollment" ADD CONSTRAINT "ClassEnrollment_studentId_fkey"
  FOREIGN KEY ("studentId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "AdministrativeInvitation" ADD CONSTRAINT "AdministrativeInvitation_universityId_fkey"
  FOREIGN KEY ("universityId") REFERENCES "University"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "AdministrativeInvitation" ADD CONSTRAINT "AdministrativeInvitation_acceptedById_fkey"
  FOREIGN KEY ("acceptedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "AdministrativeInvitation" ADD CONSTRAINT "AdministrativeInvitation_createdById_fkey"
  FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
