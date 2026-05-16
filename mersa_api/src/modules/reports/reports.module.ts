import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { FisherReport } from '../../entities/fisher-report.entity';
import { SeaReport } from '../../entities/sea-report.entity';
import { ReportsController } from './reports.controller';
import { ReportsService } from './reports.service';

@Module({
    imports: [TypeOrmModule.forFeature([FisherReport, SeaReport])],
    controllers: [ReportsController],
    providers: [ReportsService],
})
export class ReportsModule { }
