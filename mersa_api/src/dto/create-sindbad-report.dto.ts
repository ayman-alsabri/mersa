import { IsString } from 'class-validator';

export class CreateSindbadReportDto {
    @IsString()
    title: string;

    @IsString()
    description: string;

    @IsString()
    tag: string;

    @IsString()
    imageUrl: string;
}
