import { Body, Controller, Delete, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { UserRole } from '@prisma/client';
import { Request } from 'express';
import { AuthenticatedRequest } from './authenticated-user';
import { AdministrativeInvitationsService } from './administrative-invitations.service';
import { CreateAdministrativeInvitationDto } from './dto/create-administrative-invitation.dto';
import { LocalUserGuard } from './local-user.guard';
import { OidcAuthenticationGuard } from './oidc-authentication.guard';
import { Roles } from './roles.decorator';
import { RolesGuard } from './roles.guard';

@Controller('admin/invitations')
@UseGuards(OidcAuthenticationGuard, LocalUserGuard, RolesGuard)
@Roles(UserRole.UNIVERSITY_ADMIN)
export class AdministrativeInvitationsController {
  constructor(private readonly invitations: AdministrativeInvitationsService) {}

  @Post()
  create(
    @Req() request: Request & AuthenticatedRequest,
    @Body() body: CreateAdministrativeInvitationDto,
  ) {
    return this.invitations.create(request.user!, body);
  }

  @Get()
  list(@Req() request: Request & AuthenticatedRequest) {
    return this.invitations.list(request.user!);
  }

  @Delete(':invitationId')
  revoke(
    @Req() request: Request & AuthenticatedRequest,
    @Param('invitationId') invitationId: string,
  ) {
    return this.invitations.revoke(request.user!, invitationId);
  }
}
