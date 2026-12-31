import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../database/prisma.service';
import { AuthenticatedUser } from './authenticated-user';

@Injectable()
export class DeviceTokenService {
  constructor(private readonly prisma: PrismaService) {}

  async register(
    user: AuthenticatedUser,
    token: string,
    platform: string,
  ): Promise<{ id: string; platform: string; lastSeenAt: Date }> {
    return this.prisma.deviceToken.upsert({
      where: { userId_token: { userId: user.id, token } },
      create: { userId: user.id, token, platform, lastSeenAt: new Date() },
      update: { platform, lastSeenAt: new Date() },
      select: { id: true, platform: true, lastSeenAt: true },
    });
  }

  async revoke(user: AuthenticatedUser, token: string, platform: string) {
    await this.prisma.deviceToken.deleteMany({
      where: { userId: user.id, token, platform },
    });
    return { revoked: true };
  }
}
