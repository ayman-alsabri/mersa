import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('highlights')
export class Highlight {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    title: string;

    @Column()
    subtitle: string;

    @Column('float')
    price: number;

    @Column('float')
    rating: number;

    @Column()
    imageUrl: string;
}
