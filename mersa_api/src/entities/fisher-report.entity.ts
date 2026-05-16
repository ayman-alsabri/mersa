import { Column, CreateDateColumn, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('fisher_reports')
export class FisherReport {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    area: string;

    @Column()
    fishType: string;

    @Column()
    quantity: string;

    @Column()
    seaState: string;

    @Column()
    imageUrl: string;

    @CreateDateColumn()
    createdAt: Date;
}
