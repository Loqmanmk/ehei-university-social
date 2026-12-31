import { Module } from '@nestjs/common';
import { PrismaModule } from '../../database/prisma.module';
import { AdministrativeInvitationsController } from './administrative-invitations.controller';
import { AdministrativeInvitationsService } from './administrative-invitations.service';
import { InvitationAcceptanceController } from './invitation-acceptance.controller';
import { InvitationAcceptanceService } from './invitation-acceptance.service';
import { InvitationEmailService } from './invitation-email.service';
import { DeviceTokenController } from './device-token.controller';
import { DeviceTokenService } from './device-token.service';
import { LocalUserGuard } from './local-user.guard';
import { OidcAuthenticationGuard } from './oidc-authentication.guard';
import { OidcTokenVerifierService } from './oidc-token-verifier.service';
import { RolesGuard } from './roles.guard';

@Module({
  providers: [
    OidcTokenVerifierService,
    OidcAuthenticationGuard,
    LocalUserGuard,
    RolesGuard,
    AdministrativeInvitationsService,
    InvitationAcceptanceService,
    InvitationEmailService,
    DeviceTokenService,
  ],
  controllers: [
    AdministrativeInvitationsController,
    InvitationAcceptanceController,
    DeviceTokenController,
  ],
  imports: [PrismaModule],
  exports: [OidcAuthenticationGuard, LocalUserGuard, RolesGuard],
})
export class IdentityAccessModule {}
