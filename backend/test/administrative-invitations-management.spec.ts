import { InvitationStatus, UserRole } from '@prisma/client';
import { AdministrativeInvitationsService } from '../src/modules/identity-access/administrative-invitations.service';

describe('AdministrativeInvitationsService management', () => {
  const actor = {
    id: 'admin-1',
    universityId: 'university-1',
    email: 'admin@ehei.ma',
    role: UserRole.UNIVERSITY_ADMIN,
  };

  it('lists invitations inside the administrator university', async () => {
    const prisma = {
      administrativeInvitation: { findMany: jest.fn().mockResolvedValue([]) },
    };
    const service = new AdministrativeInvitationsService(prisma as never);

    await service.list(actor);

    expect(prisma.administrativeInvitation.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { universityId: 'university-1' },
      }),
    );
  });

  it('revokes only a pending invitation in the administrator university', async () => {
    const prisma = {
      administrativeInvitation: {
        findFirst: jest.fn().mockResolvedValue({ id: 'invitation-1' }),
        update: jest.fn().mockResolvedValue({
          id: 'invitation-1',
          status: InvitationStatus.REVOKED,
        }),
      },
    };
    const service = new AdministrativeInvitationsService(prisma as never);

    await expect(service.revoke(actor, 'invitation-1')).resolves.toEqual({
      id: 'invitation-1',
      status: InvitationStatus.REVOKED,
    });
    expect(prisma.administrativeInvitation.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'invitation-1' },
        data: { status: InvitationStatus.REVOKED },
      }),
    );
  });
});
