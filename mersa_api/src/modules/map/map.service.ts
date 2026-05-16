import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { MapPoint } from '../../entities/map-point.entity';

@Injectable()
export class MapService {
    constructor(
        @InjectRepository(MapPoint) private readonly mapRepo: Repository<MapPoint>,
    ) { }

    async getMapPoints() {
        const points = await this.mapRepo.find();
        return { points };
    }
}
