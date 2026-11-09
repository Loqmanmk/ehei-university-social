import { UserRole } from '@prisma/client';

export interface AuthenticatedUser {
  id: string;
  universityId: string;
  role: UserRole;
}

export interface AuthenticatedRequest {
  user?: AuthenticatedUser;
}
