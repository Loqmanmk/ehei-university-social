jest.mock('jose', () => ({
  createRemoteJWKSet: jest.fn(),
  jwtVerify: jest.fn(),
}));

import { ExecutionContext } from '@nestjs/common';
import { OidcAuthenticationGuard } from '../src/modules/identity-access/oidc-authentication.guard';
import { OidcTokenVerifierService } from '../src/modules/identity-access/oidc-token-verifier.service';

function contextFor(authorization?: string) {
  const request = {
    header: jest.fn().mockReturnValue(authorization),
  } as {
    header: jest.Mock;
    user?: unknown;
  };
  const context = {
    switchToHttp: () => ({ getRequest: () => request }),
  } as unknown as ExecutionContext;
  return { context, request };
}

describe('OidcAuthenticationGuard', () => {
  it('accepts a case-insensitive Bearer scheme and attaches the identity', async () => {
    const verifier = {
      verify: jest.fn().mockResolvedValue({
        id: 'subject-1',
        universityId: 'university-1',
        email: 'student@ehei.ma',
      }),
    } as unknown as OidcTokenVerifierService;
    const guard = new OidcAuthenticationGuard(verifier);
    const { context, request } = contextFor('bearer access-token');

    await expect(guard.canActivate(context)).resolves.toBe(true);
    expect(verifier.verify).toHaveBeenCalledWith('access-token');
    expect(request.user).toEqual({
      id: 'subject-1',
      universityId: 'university-1',
      email: 'student@ehei.ma',
    });
  });

  it('rejects requests without a Bearer token', async () => {
    const verifier = {
      verify: jest.fn(),
    } as unknown as OidcTokenVerifierService;
    const guard = new OidcAuthenticationGuard(verifier);
    const { context } = contextFor('Basic credentials');

    await expect(guard.canActivate(context)).rejects.toThrow(
      'Bearer token is required',
    );
    expect(verifier.verify).not.toHaveBeenCalled();
  });
});
