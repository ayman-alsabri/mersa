import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';

import { CurrentUser } from '../../auth/current-user.decorator';
import { JwtAuthGuard } from '../../auth/jwt-auth.guard';
import { CreateBookingDto } from '../../dto/create-booking.dto';
import { BookingsService } from './bookings.service';

@Controller('bookings')
export class BookingsController {
    constructor(private readonly bookingsService: BookingsService) { }

    @UseGuards(JwtAuthGuard)
    @Get()
    getBookings(@CurrentUser() user: { sub: string }) {
        return this.bookingsService.getBookings(user.sub);
    }

    @UseGuards(JwtAuthGuard)
    @Post()
    createBooking(
        @CurrentUser() user: { sub: string },
        @Body() body: CreateBookingDto,
    ) {
        return this.bookingsService.createBooking(user.sub, body);
    }
}
