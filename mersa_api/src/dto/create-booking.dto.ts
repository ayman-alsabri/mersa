import { IsString } from 'class-validator';

export class CreateBookingDto {
    @IsString()
    title: string;

    @IsString()
    date: string;
}
