import { Body, Controller, Post, Req, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { AuthenticatedRequest } from './authenticated-user';
import { AcceptAdministrativeInvitationDto } from './dto/accept-administrative-invitation.dto';
import { InvitationAcceptanceService } from './invitation-acceptance.service';
import { OidcAuthenticationGuard } from './oidc-authentication.guard';

@Controller('invitations')
export class InvitationAcceptanceController {
  constructor(private readonly acceptance: InvitationAcceptanceService) {}

  @Post('accept')
  @UseGuards(OidcAuthenticationGuard)
  accept(
    @Req() request: Request & AuthenticatedRequest,
    @Body() body: AcceptAdministrativeInvitationDto,
  ) {
    return this.acceptance.accept(request.user!, body);
  }
}
