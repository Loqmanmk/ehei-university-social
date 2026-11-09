import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './database/prisma.module';
import { IdentityAccessModule } from './modules/identity-access/identity-access.module';
import { UniversityStructureModule } from './modules/university-structure/university-structure.module';
import { HealthModule } from './modules/health/health.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    IdentityAccessModule,
    UniversityStructureModule,
    HealthModule,
  ],
})
export class AppModule {}
