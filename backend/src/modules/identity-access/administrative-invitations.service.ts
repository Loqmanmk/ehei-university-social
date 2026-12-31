import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InvitationStatus, UserRole } from '@prisma/client';
import { createHash, randomBytes } from 'node:crypto';
import { PrismaService } from '../../database/prisma.service';
import { AuthenticatedUser } from './authenticated-user';
import { CreateAdministrativeInvitationDto } from './dto/create-administrative-invitation.dto';
import { InvitationEmailService } from './invitation-email.service';

@Injectable()
export class AdministrativeInvitationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly email?: InvitationEmailService,
  ) {}

  async create(
    actor: AuthenticatedUser,
    input: CreateAdministrativeInvitationDto,
  ): Promise<{ id: string; email: string; role: UserRole; expiresAt: Date }> {
    if (input.role === UserRole.UNIVERSITY_ADMIN) {
      throw new BadRequestException(
        'University administrator invitations require a separate workflow',
      );
    }

    const email = input.email.trim().toLowerCase();
    const existingUser = await this.prisma.user.findFirst({
      where: { universityId: actor.universityId, email },
      select: { id: true },
    });

    if (existingUser) {
      throw new BadRequestException('An account already exists for this email');
    }

    const pendingInvitation = await this.prisma.administrativeInvitation.findFirst({
      where: {
        universityId: actor.universityId,
        email,
        status: InvitationStatus.PENDING,
        expiresAt: { gt: new Date() },
      },
      select: { id: true },
    });

    if (pendingInvitation) {
      throw new BadRequestException('A pending invitation already exists');
    }

    const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000);
    const rawToken = randomBytes(32).toString('hex');
    const tokenHash = createHash('sha256').update(rawToken).digest('hex');

    const invitation = await this.prisma.administrativeInvitation.create({
      data: {
        universityId: actor.universityId,
        email,
        role: input.role,
        tokenHash,
        expiresAt,
        createdById: actor.id,
      },
      select: { id: true, email: true, role: true, expiresAt: true },
    });

    try {
      if (!this.email) {
        throw new BadRequestException('Invitation email delivery is unavailable');
      }
      await this.email.sendInvitation({
        email,
        role: input.role,
        token: rawToken,
        expiresAt,
      });
    } catch (error) {
      await this.prisma.administrativeInvitation.update({
        where: { id: invitation.id },
        data: { status: InvitationStatus.REVOKED },
      });
      throw error;
    }

    return invitation;
  }

  async list(actor: AuthenticatedUser) {
    return this.prisma.administrativeInvitation.findMany({
      where: { universityId: actor.universityId },
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        email: true,
        role: true,
        status: true,
        expiresAt: true,
        acceptedAt: true,
        createdAt: true,
      },
    });
  }

  async revoke(actor: AuthenticatedUser, invitationId: string) {
    const invitation = await this.prisma.administrativeInvitation.findFirst({
      where: {
        id: invitationId,
        universityId: actor.universityId,
        status: InvitationStatus.PENDING,
      },
      select: { id: true },
    });

    if (!invitation) {
      throw new NotFoundException('Pending invitation not found');
    }

    return this.prisma.administrativeInvitation.update({
      where: { id: invitation.id },
      data: { status: InvitationStatus.REVOKED },
      select: { id: true, email: true, role: true, status: true },
    });
  }
}
