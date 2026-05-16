import { IsString } from 'class-validator';

export class CreateSeaReportDto {
    @IsString()
    type: string;

    @IsString()
    location: string;

    @IsString()
    severity: string;

    @IsString()
    imageUrl: string;
}
