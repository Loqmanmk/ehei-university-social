import { IsString, MaxLength, MinLength } from 'class-validator';

export class CreateFiliereDto {
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  name!: string;

  @IsString()
  @MinLength(2)
  @MaxLength(30)
  code!: string;
}
