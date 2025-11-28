import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class CreatePermissionDto {
  @ApiProperty({ example: 'users:create', description: 'Permission name' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 'users', description: 'Resource name' })
  @IsString()
  @IsNotEmpty()
  resource: string;

  @ApiProperty({ example: 'create', description: 'Action name (create, read, update, delete)' })
  @IsString()
  @IsNotEmpty()
  action: string;

  @ApiPropertyOptional({ example: 'Permission to create users', description: 'Permission description' })
  @IsString()
  @IsOptional()
  description?: string;
}
