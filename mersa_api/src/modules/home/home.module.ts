import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Highlight } from '../../entities/highlight.entity';
import { Offer } from '../../entities/offer.entity';
import { HomeController } from './home.controller';
import { HomeService } from './home.service';

@Module({
    imports: [TypeOrmModule.forFeature([Highlight, Offer])],
    controllers: [HomeController],
    providers: [HomeService],
})
export class HomeModule { }
