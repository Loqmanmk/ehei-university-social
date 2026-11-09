import { UserRole } from '@prisma/client';

export interface AuthenticatedUser {
  id: string;
  universityId: string;
  email: string;
  role?: UserRole;
}

export interface AuthenticatedRequest {
  user?: AuthenticatedUser;
}
