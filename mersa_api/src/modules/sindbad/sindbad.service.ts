import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { CreateSindbadReportDto } from '../../dto/create-sindbad-report.dto';
import { SindbadReport } from '../../entities/sindbad-report.entity';

@Injectable()
export class SindbadService {
    constructor(
        @InjectRepository(SindbadReport)
        private readonly sindbadRepo: Repository<SindbadReport>,
    ) { }

    async getFeed() {
        const feed = await this.sindbadRepo.find({
            order: { createdAt: 'DESC' },
        });

        return {
            feed: feed.map((item) => ({
                ...item,
                time: this.relativeTime(item.createdAt),
            })),
            challenges: ['تحدي الشعاب', 'صورة اليوم', 'نقاط إضافية'],
        };
    }

    async createReport(userId: string, payload: CreateSindbadReportDto) {
        const report = this.sindbadRepo.create({
            ...payload,
            userId,
        });
        await this.sindbadRepo.save(report);
        return { report };
    }

    private relativeTime(date: Date) {
        const diffMs = Date.now() - date.getTime();
        const diffMinutes = Math.floor(diffMs / 60000);

        if (diffMinutes < 60) {
            return `منذ ${diffMinutes} دقيقة`;
        }

        const diffHours = Math.floor(diffMinutes / 60);
        if (diffHours < 24) {
            return `منذ ${diffHours} ساعة`;
        }

        const diffDays = Math.floor(diffHours / 24);
        return `منذ ${diffDays} يوم`;
    }
}
