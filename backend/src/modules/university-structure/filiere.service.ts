import { BadRequestException, Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../database/prisma.service';
import { AuthenticatedUser } from '../identity-access/authenticated-user';
import { CreateFiliereDto } from './dto/create-filiere.dto';

@Injectable()
export class FiliereService {
  constructor(private readonly prisma: PrismaService) {}

  async create(actor: AuthenticatedUser, input: CreateFiliereDto) {
    try {
      return await this.prisma.filiere.create({
        data: {
          universityId: actor.universityId,
          name: input.name.trim(),
          code: input.code.trim().toUpperCase(),
        },
        select: { id: true, name: true, code: true, status: true },
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw new BadRequestException('A filiere with this code already exists');
      }
      throw error;
    }
  }
}
