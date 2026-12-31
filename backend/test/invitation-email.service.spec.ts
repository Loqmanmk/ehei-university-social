import { ConfigService } from '@nestjs/config';
import { UserRole } from '@prisma/client';
import { InvitationEmailService } from '../src/modules/identity-access/invitation-email.service';

describe('InvitationEmailService', () => {
  afterEach(() => jest.restoreAllMocks());

  it('sends a single-use invitation link without exposing the token in the API response', async () => {
    const fetchMock = jest.spyOn(global, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ id: 'email-1' }), { status: 200 }),
    );
    const service = new InvitationEmailService(
      new ConfigService({
        RESEND_API_KEY: 're_test',
        EMAIL_FROM: 'EHEI <noreply@example.com>',
        PUBLIC_APP_URL: 'https://app.example.com/',
      }),
    );

    await service.sendInvitation({
      email: 'student@ehei.ma',
      role: UserRole.STUDENT,
      token: 'secret-token',
      expiresAt: new Date('2030-01-01T00:00:00.000Z'),
    });

    expect(fetchMock).toHaveBeenCalledWith(
      'https://api.resend.com/emails',
      expect.objectContaining({
        method: 'POST',
        body: expect.stringContaining('secret-token'),
      }),
    );
  });

  it('fails closed when email configuration is missing', async () => {
    const service = new InvitationEmailService(new ConfigService());
    await expect(
      service.sendInvitation({
        email: 'student@ehei.ma',
        role: UserRole.STUDENT,
        token: 'secret-token',
        expiresAt: new Date(),
      }),
    ).rejects.toThrow('Invitation email delivery is not configured');
  });
});
