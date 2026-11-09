import { BadRequestException, ConflictException, UnauthorizedException } from '@nestjs/common';
import { InvitationStatus, UserRole, UserStatus } from '@prisma/client';
import { createHash } from 'node:crypto';
import { InvitationAcceptanceService } from '../src/modules/identity-access/invitation-acceptance.service';

describe('InvitationAcceptanceService', () => {
  const token = 'a'.repeat(32);
  const tokenHash = createHash('sha256').update(token).digest('hex');
  const identity = {
    id: 'oidc-user-123',
    universityId: 'university-1',
    email: 'student@university.example',
  };
  const invitation = {
    id: 'invitation-1',
    universityId: 'university-1',
    email: identity.email,
    role: UserRole.STUDENT,
    tokenHash,
    status: InvitationStatus.PENDING,
    expiresAt: new Date(Date.now() + 60_000),
  };

  function createService(overrides: Record<string, unknown> = {}) {
    const transaction = {
      user: {
        create: jest.fn().mockResolvedValue({
          id: 'user-1',
          email: identity.email,
          role: UserRole.STUDENT,
        }),
      },
      administrativeInvitation: {
        update: jest.fn().mockResolvedValue(undefined),
      },
    };
    const prisma = {
      administrativeInvitation: {
        findFirst: jest.fn().mockResolvedValue(invitation),
      },
      user: {
        findFirst: jest.fn().mockResolvedValue(null),
      },
      $transaction: jest.fn(async (callback: (tx: typeof transaction) => unknown) =>
        callback(transaction),
      ),
      ...overrides,
    };

    return {
      service: new InvitationAcceptanceService(prisma as never),
      prisma,
      transaction,
    };
  }

  it('creates a user and accepts the invitation in one transaction', async () => {
    const { service, prisma, transaction } = createService();

    const result = await service.accept(identity, {
      token,
      firstName: 'Ada',
      lastName: 'Lovelace',
    });

    expect(result).toEqual({
      id: 'user-1',
      email: identity.email,
      role: UserRole.STUDENT,
    });
    expect(prisma.$transaction).toHaveBeenCalledTimes(1);
    expect(transaction.user.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          oidcSubject: identity.id,
          status: UserStatus.ACTIVE,
        }),
      }),
    );
    expect(transaction.administrativeInvitation.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: invitation.id },
        data: expect.objectContaining({ status: InvitationStatus.ACCEPTED }),
      }),
    );
  });

  it('rejects an invalid invitation', async () => {
    const { service } = createService({
      administrativeInvitation: { findFirst: jest.fn().mockResolvedValue(null) },
    });

    await expect(
      service.accept(identity, { token, firstName: 'Ada', lastName: 'Lovelace' }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('rejects an invitation for a different email', async () => {
    const { service } = createService();

    await expect(
      service.accept(
        { ...identity, email: 'other@university.example' },
        { token, firstName: 'Ada', lastName: 'Lovelace' },
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('rejects an existing local account', async () => {
    const { service } = createService({
      user: { findFirst: jest.fn().mockResolvedValue({ id: 'existing-user' }) },
    });

    await expect(
      service.accept(identity, { token, firstName: 'Ada', lastName: 'Lovelace' }),
    ).rejects.toBeInstanceOf(ConflictException);
  });
});
