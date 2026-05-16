import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { Service } from '../../entities/service.entity';

@Injectable()
export class ServicesService {
    constructor(
        @InjectRepository(Service) private readonly serviceRepo: Repository<Service>,
    ) { }

    async getServices() {
        const services = await this.serviceRepo.find();

        return {
            boats: services.filter((item) => item.type === 'boat'),
            hotels: services.filter((item) => item.type === 'hotel'),
            restaurants: services.filter((item) => item.type === 'restaurant'),
            trips: services.filter((item) => item.type === 'trip'),
        };
    }
}
