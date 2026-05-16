import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import * as bcrypt from 'bcryptjs';
import { Repository } from 'typeorm';

import { Booking } from '../entities/booking.entity';
import { User } from '../entities/user.entity';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';

@Injectable()
export class AuthService {
    constructor(
        @InjectRepository(User) private readonly userRepo: Repository<User>,
        @InjectRepository(Booking)
        private readonly bookingRepo: Repository<Booking>,
        private readonly jwtService: JwtService,
    ) { }

    async register(payload: RegisterDto) {
        const existing = await this.userRepo.findOne({
            where: { email: payload.email.toLowerCase() },
        });

        if (existing) {
            throw new UnauthorizedException('Email already registered');
        }

        const passwordHash = await bcrypt.hash(payload.password, 10);
        const user = this.userRepo.create({
            name: payload.name,
            email: payload.email.toLowerCase(),
            passwordHash,
            role: 'tourist',
            points: 0,
        });

        await this.userRepo.save(user);

        return this.buildAuthResponse(user);
    }

    async login(payload: LoginDto) {
        const user = await this.userRepo.findOne({
            where: { email: payload.email.toLowerCase() },
        });

        if (!user) {
            throw new UnauthorizedException('Invalid credentials');
        }

        const match = await bcrypt.compare(payload.password, user.passwordHash);
        if (!match) {
            throw new UnauthorizedException('Invalid credentials');
        }

        return this.buildAuthResponse(user);
    }

    async getProfile(userId: string) {
        const user = await this.userRepo.findOne({ where: { id: userId } });
        const bookings = await this.bookingRepo.find({
            where: { userId },
            order: { createdAt: 'DESC' },
        });

        return {
            user: {
                id: user?.id,
                name: user?.name,
                email: user?.email,
                role: user?.role,
                points: user?.points,
            },
            bookings: bookings.map((booking) => ({
                id: booking.id,
                title: booking.title,
                date: booking.date,
                status: booking.status,
            })),
        };
    }

    private buildAuthResponse(user: User) {
        const token = this.jwtService.sign({
            sub: user.id,
            email: user.email,
            role: user.role,
        });

        return {
            token,
            user: {
                id: user.id,
                name: user.name,
                email: user.email,
                role: user.role,
                points: user.points,
            },
        };
    }
}
