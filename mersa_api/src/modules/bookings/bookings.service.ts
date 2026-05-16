import { Injectable, UnauthorizedException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { CreateBookingDto } from '../../dto/create-booking.dto';
import { Booking } from '../../entities/booking.entity';
import { User } from '../../entities/user.entity';

@Injectable()
export class BookingsService {
    constructor(
        @InjectRepository(Booking)
        private readonly bookingRepo: Repository<Booking>,
        @InjectRepository(User)
        private readonly userRepo: Repository<User>,
    ) { }

    async getBookings(userId: string) {
        const bookings = await this.bookingRepo.find({
            where: { userId },
            order: { createdAt: 'DESC' },
        });

        return {
            bookings: bookings.map((booking) => ({
                id: booking.id,
                title: booking.title,
                date: booking.date,
                status: booking.status,
            })),
        };
    }

    async createBooking(userId: string, payload: CreateBookingDto) {
        const user = await this.userRepo.findOne({ where: { id: userId } });
        if (!user) {
            throw new UnauthorizedException('User not found');
        }

        const booking = this.bookingRepo.create({
            title: payload.title,
            date: payload.date,
            status: 'مؤكد',
            userId,
        });

        await this.bookingRepo.save(booking);

        return {
            booking: {
                id: booking.id,
                title: booking.title,
                date: booking.date,
                status: booking.status,
            },
        };
    }
}
