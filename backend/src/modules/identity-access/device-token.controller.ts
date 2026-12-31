import { Body, Controller, Delete, Post, Req, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { AuthenticatedRequest } from './authenticated-user';
import { DeviceTokenService } from './device-token.service';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';
import { LocalUserGuard } from './local-user.guard';
import { OidcAuthenticationGuard } from './oidc-authentication.guard';

@Controller('me/device-tokens')
@UseGuards(OidcAuthenticationGuard, LocalUserGuard)
export class DeviceTokenController {
  constructor(private readonly tokens: DeviceTokenService) {}

  @Post()
  register(
    @Req() request: Request & AuthenticatedRequest,
    @Body() body: RegisterDeviceTokenDto,
  ) {
    return this.tokens.register(request.user!, body.token, body.platform);
  }

  @Delete()
  revoke(
    @Req() request: Request & AuthenticatedRequest,
    @Body() body: RegisterDeviceTokenDto,
  ) {
    return this.tokens.revoke(request.user!, body.token, body.platform);
  }
}
