import { Module } from '@nestjs/common';
import { IdentityAccessModule } from '../identity-access/identity-access.module';
import { FiliereController } from './filiere.controller';
import { FiliereService } from './filiere.service';

@Module({
  imports: [IdentityAccessModule],
  controllers: [FiliereController],
  providers: [FiliereService],
})
export class UniversityStructureModule {}
