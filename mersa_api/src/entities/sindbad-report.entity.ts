import { Column, CreateDateColumn, Entity, PrimaryGeneratedColumn } from 'typeorm';

@Entity('sindbad_reports')
export class SindbadReport {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    title: string;

    @Column()
    description: string;

    @Column()
    tag: string;

    @Column()
    imageUrl: string;

    @Column({ type: 'text', nullable: true })
    userId?: string | null;

    @CreateDateColumn()
    createdAt: Date;
}
