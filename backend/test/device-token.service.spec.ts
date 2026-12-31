import { DeviceTokenService } from '../src/modules/identity-access/device-token.service';

describe('DeviceTokenService', () => {
  it('upserts a token only for the authenticated user', async () => {
    const prisma = {
      deviceToken: {
        upsert: jest.fn().mockResolvedValue({
          id: 'device-token-1',
          platform: 'android',
          lastSeenAt: new Date(),
        }),
      },
    };
    const service = new DeviceTokenService(prisma as never);

    await service.register(
      {
        id: 'user-1',
        universityId: 'university-1',
        email: 'student@ehei.ma',
      },
      'a'.repeat(32),
      'android',
    );

    expect(prisma.deviceToken.upsert).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { userId_token: { userId: 'user-1', token: 'a'.repeat(32) } },
        create: expect.objectContaining({ userId: 'user-1', platform: 'android' }),
      }),
    );
  });

  it('revokes only the authenticated user token on the requested platform', async () => {
    const prisma = {
      deviceToken: { deleteMany: jest.fn().mockResolvedValue({ count: 1 }) },
    };
    const service = new DeviceTokenService(prisma as never);

    await service.revoke(
      { id: 'user-1', universityId: 'university-1', email: 'student@ehei.ma' },
      'b'.repeat(32),
      'ios',
    );

    expect(prisma.deviceToken.deleteMany).toHaveBeenCalledWith({
      where: { userId: 'user-1', token: 'b'.repeat(32), platform: 'ios' },
    });
  });
});
