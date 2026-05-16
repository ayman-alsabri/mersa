import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { MapPoint } from '../../entities/map-point.entity';
import { MapController } from './map.controller';
import { MapService } from './map.service';

@Module({
    imports: [TypeOrmModule.forFeature([MapPoint])],
    controllers: [MapController],
    providers: [MapService],
})
export class MapModule { }
