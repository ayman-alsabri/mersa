import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';

import { CurrentUser } from '../../auth/current-user.decorator';
import { JwtAuthGuard } from '../../auth/jwt-auth.guard';
import { CreateSindbadReportDto } from '../../dto/create-sindbad-report.dto';
import { SindbadService } from './sindbad.service';

@Controller('sindbad')
export class SindbadController {
    constructor(private readonly sindbadService: SindbadService) { }

    @Get('feed')
    getSindbadFeed() {
        return this.sindbadService.getFeed();
    }

    @UseGuards(JwtAuthGuard)
    @Post('report')
    createReport(
        @CurrentUser() user: { sub: string },
        @Body() body: CreateSindbadReportDto,
    ) {
        return this.sindbadService.createReport(user.sub, body);
    }
}
