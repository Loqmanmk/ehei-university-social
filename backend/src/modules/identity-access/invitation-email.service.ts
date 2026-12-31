import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { UserRole } from '@prisma/client';

@Injectable()
export class InvitationEmailService {
  constructor(private readonly config: ConfigService) {}

  async sendInvitation(input: {
    email: string;
    role: UserRole;
    token: string;
    expiresAt: Date;
  }): Promise<void> {
    const apiKey = this.config.get<string>('RESEND_API_KEY');
    const from = this.config.get<string>('EMAIL_FROM');
    const appUrl = this.config.get<string>('PUBLIC_APP_URL');

    if (!apiKey || !from || !appUrl) {
      throw new ServiceUnavailableException(
        'Invitation email delivery is not configured',
      );
    }

    const invitationUrl = `${appUrl.replace(/\/$/, '')}/accept-invitation?token=${encodeURIComponent(input.token)}`;
    const roleLabel = input.role === UserRole.PROFESSOR ? 'professeur' : 'étudiant';
    const expiresLabel = input.expiresAt.toLocaleString('fr-FR', {
      dateStyle: 'short',
      timeStyle: 'short',
      timeZone: 'UTC',
    });

    const response = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from,
        to: [input.email],
        subject: 'Votre invitation à EHEI Connect',
        html: `
          <h1>Bienvenue sur EHEI Connect</h1>
          <p>Vous êtes invité(e) à rejoindre votre université en tant que ${roleLabel}.</p>
          <p><a href="${invitationUrl}">Accepter l'invitation</a></p>
          <p>Ce lien expire le ${expiresLabel} UTC et ne peut être utilisé qu'une seule fois.</p>
          <p>Si vous n'attendiez pas cette invitation, ignorez cet e-mail.</p>
        `,
      }),
    });

    if (!response.ok) {
      throw new ServiceUnavailableException('Invitation email delivery failed');
    }
  }
}
