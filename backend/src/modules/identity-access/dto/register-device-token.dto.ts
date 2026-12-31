import { IsIn, IsString, Length } from 'class-validator';

export class RegisterDeviceTokenDto {
  @IsString()
  @Length(20, 4096)
  token!: string;

  @IsString()
  @IsIn(['android', 'ios'])
  platform!: string;
}
