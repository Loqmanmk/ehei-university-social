import { PrismaClient, UserRole, UserStatus } from '@prisma/client';

const prisma = new PrismaClient();

function requiredEnv(name: string): string {
  const value = process.env[name]?.trim();
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

async function main(): Promise<void> {
  const universityName = requiredEnv('BOOTSTRAP_UNIVERSITY_NAME');
  const email = requiredEnv('BOOTSTRAP_ADMIN_EMAIL').toLowerCase();
  const oidcSubject = requiredEnv('BOOTSTRAP_ADMIN_OIDC_SUBJECT');
  const firstName = requiredEnv('BOOTSTRAP_ADMIN_FIRST_NAME');
  const lastName = requiredEnv('BOOTSTRAP_ADMIN_LAST_NAME');

  const university = await prisma.university.upsert({
    where: { id: 'primary-university' },
    update: { name: universityName, status: 'ACTIVE' },
    create: {
      id: 'primary-university',
      name: universityName,
      status: 'ACTIVE',
    },
  });

  const admin = await prisma.user.upsert({
    where: { oidcSubject },
    update: {
      universityId: university.id,
      email,
      firstName,
      lastName,
      role: UserRole.UNIVERSITY_ADMIN,
      status: UserStatus.ACTIVE,
    },
    create: {
      universityId: university.id,
      email,
      oidcSubject,
      firstName,
      lastName,
      role: UserRole.UNIVERSITY_ADMIN,
      status: UserStatus.ACTIVE,
    },
    select: { id: true, email: true, role: true },
  });

  console.log(
    JSON.stringify({ universityId: university.id, admin }, null, 2),
  );
}

main()
  .catch((error: unknown) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
