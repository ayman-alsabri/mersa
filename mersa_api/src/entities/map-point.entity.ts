import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('map_points')
export class MapPoint {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    title: string;

    @Column()
    description: string;

    @Column()
    status: string;

    @Column('float')
    lat: number;

    @Column('float')
    lng: number;

    @Column()
    imageUrl: string;
}
