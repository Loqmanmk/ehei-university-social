import { Injectable, UnauthorizedException } from '@nestjs/common';
import { createRemoteJWKSet, jwtVerify, JWTPayload } from 'jose';
import { AuthenticatedUser } from './authenticated-user';

interface OidcClaims extends JWTPayload {
  university_id?: string;
  email?: string;
}

@Injectable()
export class OidcTokenVerifierService {
  private readonly issuer = this.requiredEnv('OIDC_ISSUER_URL');
  private readonly audience = this.requiredEnv('OIDC_AUDIENCE');
  private readonly jwks = createRemoteJWKSet(
    new URL(this.requiredEnv('OIDC_JWKS_URL')),
  );

  async verify(accessToken: string): Promise<AuthenticatedUser> {
    try {
      const { payload } = await jwtVerify<OidcClaims>(accessToken, this.jwks, {
        issuer: this.issuer,
        audience: this.audience,
      });

      if (
        typeof payload.sub !== 'string' ||
        typeof payload.email !== 'string' ||
        typeof payload.university_id !== 'string'
      ) {
        throw new UnauthorizedException('Required identity claims are missing');
      }

      const email = payload.email.trim().toLowerCase();
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        throw new UnauthorizedException('Invalid email claim');
      }

      return {
        id: payload.sub,
        universityId: payload.university_id,
        email,
      };
    } catch {
      throw new UnauthorizedException('Invalid access token');
    }
  }

  private requiredEnv(name: string): string {
    const value = process.env[name];
    if (!value) {
      throw new Error(`Missing required environment variable: ${name}`);
    }
    return value;
  }
}
