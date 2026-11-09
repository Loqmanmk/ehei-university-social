import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { PrismaService } from '../../database/prisma.service';
import { AuthenticatedRequest } from './authenticated-user';

@Injectable()
export class LocalUserGuard implements CanActivate {
  constructor(private readonly prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<AuthenticatedRequest>();
    const identity = request.user;

    if (!identity) {
      throw new UnauthorizedException('Authentication is required');
    }

    const user = await this.prisma.user.findFirst({
      where: {
        oidcSubject: identity.id,
        universityId: identity.universityId,
        status: 'ACTIVE',
      },
      select: {
        id: true,
        universityId: true,
        email: true,
        role: true,
      },
    });

    if (!user) {
      throw new UnauthorizedException('No active local account was found');
    }

    request.user = user;
    return true;
  }
}
