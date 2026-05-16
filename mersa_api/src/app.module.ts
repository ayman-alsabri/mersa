import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AuthModule } from './modules/auth/auth.module';
import { BookingsModule } from './modules/bookings/bookings.module';
import { DatabaseModule } from './modules/database/database.module';
import { HomeModule } from './modules/home/home.module';
import { MapModule } from './modules/map/map.module';
import { ReportsModule } from './modules/reports/reports.module';
import { ServicesModule } from './modules/services/services.module';
import { SindbadModule } from './modules/sindbad/sindbad.module';
import { UploadsModule } from './modules/uploads/uploads.module';

@Module({
  imports: [
    DatabaseModule,
    AuthModule,
    HomeModule,
    ServicesModule,
    SindbadModule,
    MapModule,
    BookingsModule,
    ReportsModule,
    UploadsModule,
  ],
  controllers: [AppController],
  providers: [],
})
export class AppModule { }
