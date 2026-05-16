import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';

import { CurrentUser } from '../../auth/current-user.decorator';
import { JwtAuthGuard } from '../../auth/jwt-auth.guard';
import { CreateSeaReportDto } from '../../dto/create-sea-report.dto';
import { ReportsService } from './reports.service';

@Controller('reports')
export class ReportsController {
    constructor(private readonly reportsService: ReportsService) { }

    @Get('fisher')
    getFisherReports() {
        return this.reportsService.getFisherReports();
    }

    @Get('sea')
    getSeaReports() {
        return this.reportsService.getSeaReports();
    }

    @UseGuards(JwtAuthGuard)
    @Post('sea')
    createSeaReport(
        @CurrentUser() user: { sub: string },
        @Body() body: CreateSeaReportDto,
    ) {
        return this.reportsService.createSeaReport(user.sub, body);
    }
}
