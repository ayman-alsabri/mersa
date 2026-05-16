import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { CreateSeaReportDto } from '../../dto/create-sea-report.dto';
import { FisherReport } from '../../entities/fisher-report.entity';
import { SeaReport } from '../../entities/sea-report.entity';

@Injectable()
export class ReportsService {
    constructor(
        @InjectRepository(FisherReport)
        private readonly fisherRepo: Repository<FisherReport>,
        @InjectRepository(SeaReport)
        private readonly seaRepo: Repository<SeaReport>,
    ) { }

    async getFisherReports() {
        const reports = await this.fisherRepo.find({
            order: { createdAt: 'DESC' },
        });
        return { reports };
    }

    async getSeaReports() {
        const reports = await this.seaRepo.find({
            order: { createdAt: 'DESC' },
        });
        return { reports };
    }

    async createSeaReport(userId: string, payload: CreateSeaReportDto) {
        const report = this.seaRepo.create({
            ...payload,
            userId,
        });
        await this.seaRepo.save(report);
        return { report };
    }
}
