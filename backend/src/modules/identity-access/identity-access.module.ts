import { Module } from '@nestjs/common';
import { OidcAuthenticationGuard } from './oidc-authentication.guard';
import { OidcTokenVerifierService } from './oidc-token-verifier.service';
import { RolesGuard } from './roles.guard';

@Module({
  providers: [
    OidcTokenVerifierService,
    OidcAuthenticationGuard,
    RolesGuard,
  ],
  exports: [OidcAuthenticationGuard, RolesGuard],
})
export class IdentityAccessModule {}
