import { Body, Controller, Post, Req, UseGuards } from '@nestjs/common';
import { UserRole } from '@prisma/client';
import { Request } from 'express';
import { AuthenticatedRequest } from '../identity-access/authenticated-user';
import { LocalUserGuard } from '../identity-access/local-user.guard';
import { OidcAuthenticationGuard } from '../identity-access/oidc-authentication.guard';
import { Roles } from '../identity-access/roles.decorator';
import { RolesGuard } from '../identity-access/roles.guard';
import { CreateFiliereDto } from './dto/create-filiere.dto';
import { FiliereService } from './filiere.service';

@Controller('admin/filieres')
@UseGuards(OidcAuthenticationGuard, LocalUserGuard, RolesGuard)
@Roles(UserRole.UNIVERSITY_ADMIN)
export class FiliereController {
  constructor(private readonly filieres: FiliereService) {}

  @Post()
  create(
    @Req() request: Request & AuthenticatedRequest,
    @Body() body: CreateFiliereDto,
  ) {
    return this.filieres.create(request.user!, body);
  }
}
