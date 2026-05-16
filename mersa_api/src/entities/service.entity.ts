import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('services')
export class Service {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    type: string;

    @Column()
    title: string;

    @Column()
    subtitle: string;

    @Column('float')
    price: number;

    @Column()
    imageUrl: string;
}
