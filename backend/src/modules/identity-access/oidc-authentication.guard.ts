import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { Request } from 'express';
import { AuthenticatedRequest } from './authenticated-user';
import { OidcTokenVerifierService } from './oidc-token-verifier.service';

@Injectable()
export class OidcAuthenticationGuard implements CanActivate {
  constructor(private readonly verifier: OidcTokenVerifierService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<
      Request & AuthenticatedRequest
    >();
    const authorization = request.header('authorization');
    const token = authorization?.startsWith('Bearer ')
      ? authorization.slice('Bearer '.length).trim()
      : undefined;

    if (!token) {
      throw new UnauthorizedException('Bearer token is required');
    }

    request.user = await this.verifier.verify(token);
    return true;
  }
}
