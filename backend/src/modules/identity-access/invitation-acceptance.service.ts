import {
  BadRequestException,
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { InvitationStatus, UserStatus } from '@prisma/client';
import { createHash } from 'node:crypto';
import { PrismaService } from '../../database/prisma.service';
import { AuthenticatedUser } from './authenticated-user';
import { AcceptAdministrativeInvitationDto } from './dto/accept-administrative-invitation.dto';

@Injectable()
export class InvitationAcceptanceService {
  constructor(private readonly prisma: PrismaService) {}

  async accept(
    identity: AuthenticatedUser,
    input: AcceptAdministrativeInvitationDto,
  ): Promise<{ id: string; email: string; role: string }> {
    const tokenHash = createHash('sha256').update(input.token).digest('hex');
    const email = identity.email.trim().toLowerCase();
    const invitation = await this.prisma.administrativeInvitation.findFirst({
      where: {
        tokenHash,
        status: InvitationStatus.PENDING,
        expiresAt: { gt: new Date() },
      },
    });

    if (!invitation) {
      throw new BadRequestException('Invitation is invalid or expired');
    }
    if (invitation.email !== email) {
      throw new UnauthorizedException(
        'The authenticated email does not match the invitation',
      );
    }

    const existingUser = await this.prisma.user.findFirst({
      where: {
        OR: [
          { oidcSubject: identity.id },
          { universityId: invitation.universityId, email },
        ],
      },
      select: { id: true },
    });
    if (existingUser) {
      throw new ConflictException('An account already exists for this identity');
    }

    return this.prisma.$transaction(async (transaction) => {
      const user = await transaction.user.create({
        data: {
          universityId: invitation.universityId,
          email,
          oidcSubject: identity.id,
          firstName: input.firstName.trim(),
          lastName: input.lastName.trim(),
          role: invitation.role,
          status: UserStatus.ACTIVE,
        },
        select: { id: true, email: true, role: true },
      });

      await transaction.administrativeInvitation.update({
        where: { id: invitation.id },
        data: {
          status: InvitationStatus.ACCEPTED,
          acceptedAt: new Date(),
          acceptedById: user.id,
        },
      });

      return user;
    });
  }
}
