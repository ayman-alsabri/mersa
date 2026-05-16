import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { Highlight } from '../../entities/highlight.entity';
import { Offer } from '../../entities/offer.entity';

@Injectable()
export class HomeService {
    constructor(
        @InjectRepository(Highlight)
        private readonly highlightRepo: Repository<Highlight>,
        @InjectRepository(Offer)
        private readonly offerRepo: Repository<Offer>,
    ) { }

    async getHome() {
        const highlights = await this.highlightRepo.find();
        const offers = await this.offerRepo.find();

        return {
            highlights,
            offers,
            activities: ['صيد', 'غوص', 'استرخاء', 'تصوير بحري', 'رحلات جماعية'],
        };
    }
}
