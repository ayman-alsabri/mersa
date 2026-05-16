import {
    Column,
    CreateDateColumn,
    Entity,
    OneToMany,
    PrimaryGeneratedColumn,
} from 'typeorm';

import { Booking } from './booking.entity';

@Entity('users')
export class User {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    name: string;

    @Column({ unique: true })
    email: string;

    @Column()
    passwordHash: string;

    @Column({ default: 'tourist' })
    role: string;

    @Column({ default: 0 })
    points: number;

    @CreateDateColumn()
    createdAt: Date;

    @OneToMany(() => Booking, (booking) => booking.user)
    bookings: Booking[];
}
