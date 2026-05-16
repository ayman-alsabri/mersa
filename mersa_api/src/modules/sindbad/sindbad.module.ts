import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { SindbadReport } from '../../entities/sindbad-report.entity';
import { SindbadController } from './sindbad.controller';
import { SindbadService } from './sindbad.service';

@Module({
    imports: [TypeOrmModule.forFeature([SindbadReport])],
    controllers: [SindbadController],
    providers: [SindbadService],
})
export class SindbadModule { }
