import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { DataSeedService } from '../../data-seed.service';
import { Booking } from '../../entities/booking.entity';
import { FisherReport } from '../../entities/fisher-report.entity';
import { Highlight } from '../../entities/highlight.entity';
import { MapPoint } from '../../entities/map-point.entity';
import { Offer } from '../../entities/offer.entity';
import { SeaReport } from '../../entities/sea-report.entity';
import { Service } from '../../entities/service.entity';
import { SindbadReport } from '../../entities/sindbad-report.entity';
import { User } from '../../entities/user.entity';

@Module({
    imports: [
        TypeOrmModule.forRoot({
            type: 'sqlite',
            database: 'mersa.db',
            entities: [
                User,
                Booking,
                Service,
                Highlight,
                Offer,
                SindbadReport,
                MapPoint,
                FisherReport,
                SeaReport,
            ],
            synchronize: true,
        }),
        TypeOrmModule.forFeature([
            User,
            Booking,
            Service,
            Highlight,
            Offer,
            SindbadReport,
            MapPoint,
            FisherReport,
            SeaReport,
        ]),
    ],
    providers: [DataSeedService],
    exports: [TypeOrmModule, DataSeedService],
})
export class DatabaseModule { }
