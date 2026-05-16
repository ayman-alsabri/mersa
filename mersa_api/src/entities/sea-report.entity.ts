import { Column, CreateDateColumn, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('sea_reports')
export class SeaReport {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    type: string;

    @Column()
    location: string;

    @Column()
    severity: string;

    @Column()
    imageUrl: string;

    @Column({ type: 'text', nullable: true })
    userId?: string | null;

    @CreateDateColumn()
    createdAt: Date;
}
