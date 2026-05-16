import { Injectable, OnModuleInit } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { FisherReport } from './entities/fisher-report.entity';
import { Highlight } from './entities/highlight.entity';
import { MapPoint } from './entities/map-point.entity';
import { Offer } from './entities/offer.entity';
import { SeaReport } from './entities/sea-report.entity';
import { Service } from './entities/service.entity';
import { SindbadReport } from './entities/sindbad-report.entity';

@Injectable()
export class DataSeedService implements OnModuleInit {
    constructor(
        @InjectRepository(Service)
        private readonly serviceRepo: Repository<Service>,
        @InjectRepository(Highlight)
        private readonly highlightRepo: Repository<Highlight>,
        @InjectRepository(Offer)
        private readonly offerRepo: Repository<Offer>,
        @InjectRepository(SindbadReport)
        private readonly sindbadRepo: Repository<SindbadReport>,
        @InjectRepository(MapPoint)
        private readonly mapRepo: Repository<MapPoint>,
        @InjectRepository(FisherReport)
        private readonly fisherRepo: Repository<FisherReport>,
        @InjectRepository(SeaReport)
        private readonly seaRepo: Repository<SeaReport>,
    ) { }

    async onModuleInit() {
        await this.seedServices();
        await this.seedHome();
        await this.seedSindbad();
        await this.seedMap();
        await this.seedReports();
    }

    private async seedServices() {
        const count = await this.serviceRepo.count();
        if (count > 0) return;

        await this.serviceRepo.save([
            {
                type: 'boat',
                title: 'قارب السعيدة',
                subtitle: 'سعة 8 أشخاص - مرشد بحري',
                price: 120,
                imageUrl:
                    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'boat',
                title: 'يخت السندباد',
                subtitle: 'رحلة VIP مع ضيافة',
                price: 420,
                imageUrl:
                    'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'hotel',
                title: 'فندق المرجان',
                subtitle: 'إطلالة بحرية + إفطار',
                price: 90,
                imageUrl:
                    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80',
            },
            {
                type: 'hotel',
                title: 'منتجع القمر الأزرق',
                subtitle: 'مسبح خاص وخدمة نقل',
                price: 160,
                imageUrl:
                    'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'restaurant',
                title: 'مطعم رياح البحر',
                subtitle: 'مأكولات بحرية طازجة',
                price: 45,
                imageUrl:
                    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'restaurant',
                title: 'مذاق الساحل',
                subtitle: 'جلسات خارجية وموسيقى',
                price: 60,
                imageUrl:
                    'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'trip',
                title: 'رحلة غوص في سقطرى',
                subtitle: '6 ساعات مع مرشد معتمد',
                price: 200,
                imageUrl:
                    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=400&q=80',
            },
            {
                type: 'trip',
                title: 'صيد تونة في المخا',
                subtitle: '4 ساعات + معدات كاملة',
                price: 140,
                imageUrl:
                    'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=400&q=80',
            },
        ]);
    }

    private async seedHome() {
        const highlightsCount = await this.highlightRepo.count();
        if (highlightsCount === 0) {
            await this.highlightRepo.save([
                {
                    title: 'سقطرى',
                    subtitle: 'غوص بين الشعاب النادرة',
                    price: 120,
                    rating: 4.9,
                    imageUrl:
                        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80',
                },
                {
                    title: 'المخا',
                    subtitle: 'رحلة صيد مع أدلة محليين',
                    price: 90,
                    rating: 4.7,
                    imageUrl:
                        'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=800&q=80',
                },
                {
                    title: 'عدن',
                    subtitle: 'غروب بحري مع مطاعم ساحلية',
                    price: 70,
                    rating: 4.6,
                    imageUrl:
                        'https://images.unsplash.com/photo-1504608524841-42fe6f032b4b?auto=format&fit=crop&w=800&q=80',
                },
            ]);
        }

        const offersCount = await this.offerRepo.count();
        if (offersCount === 0) {
            await this.offerRepo.save([
                {
                    title: 'قارب خاص ليوم كامل',
                    subtitle: 'حتى 6 أشخاص + معدات صيد',
                    price: '240 ر.س',
                    imageUrl:
                        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=400&q=80',
                },
                {
                    title: 'حجز فندق ساحلي',
                    subtitle: 'ليلتان مع إفطار بحري',
                    price: '180 ر.س',
                    imageUrl:
                        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80',
                },
                {
                    title: 'جولة غوص احترافية',
                    subtitle: 'مرشد + معدات كاملة',
                    price: '150 ر.س',
                    imageUrl:
                        'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=400&q=80',
                },
            ]);
        }
    }

    private async seedSindbad() {
        const count = await this.sindbadRepo.count();
        if (count > 0) return;

        await this.sindbadRepo.save([
            {
                title: 'توثيق سلحفاة نادرة',
                description: 'تم رصد سلحفاة بحرية بالقرب من جزيرة كمران.',
                tag: 'Citizen Science',
                imageUrl:
                    'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=800&q=80',
            },
            {
                title: 'تنبيه تلوث محدود',
                description: 'بلاغ عن بقعة زيت صغيرة قرب شاطئ الغدير.',
                tag: 'تنبيه بيئي',
                imageUrl:
                    'https://images.unsplash.com/photo-1501426026826-31c667bdf23d?auto=format&fit=crop&w=800&q=80',
            },
            {
                title: 'حملة تنظيف الشاطئ',
                description: 'دعوة للمشاركة في حملة تنظيف الساحل يوم الجمعة.',
                tag: 'مبادرة',
                imageUrl:
                    'https://images.unsplash.com/photo-1509099836639-18ba1795216d?auto=format&fit=crop&w=800&q=80',
            },
        ]);
    }

    private async seedMap() {
        const count = await this.mapRepo.count();
        if (count > 0) return;

        await this.mapRepo.save([
            {
                title: 'منطقة صيد نشطة',
                description: 'تجمعات تونة على بعد 6 كم',
                status: 'نشطة',
                lat: 12.7855,
                lng: 45.0187,
                imageUrl:
                    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=400&q=80',
            },
            {
                title: 'محميّة بحرية',
                description: 'موقع محمي يمنع الصيد',
                status: 'محمي',
                lat: 12.8359,
                lng: 45.0231,
                imageUrl:
                    'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=400&q=80',
            },
            {
                title: 'رصيف القوارب',
                description: 'قوارب متاحة للحجز',
                status: 'متاح',
                lat: 12.7963,
                lng: 45.0358,
                imageUrl:
                    'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=400&q=80',
            },
        ]);
    }

    private async seedReports() {
        const fisherCount = await this.fisherRepo.count();
        if (fisherCount === 0) {
            await this.fisherRepo.save([
                {
                    area: 'سواحل المخا',
                    fishType: 'تونة',
                    quantity: 'متوسط',
                    seaState: 'هادئ',
                    imageUrl:
                        'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=400&q=80',
                },
                {
                    area: 'سواحل عدن',
                    fishType: 'هامور',
                    quantity: 'مرتفع',
                    seaState: 'معتدل',
                    imageUrl:
                        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=400&q=80',
                },
            ]);
        }

        const seaCount = await this.seaRepo.count();
        if (seaCount === 0) {
            await this.seaRepo.save([
                {
                    type: 'تلوث بلاستيكي',
                    location: 'شاطئ الغدير',
                    severity: 'متوسط',
                    imageUrl:
                        'https://images.unsplash.com/photo-1501426026826-31c667bdf23d?auto=format&fit=crop&w=400&q=80',
                },
                {
                    type: 'كائن بحري نادر',
                    location: 'جزيرة كمران',
                    severity: 'منخفض',
                    imageUrl:
                        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=400&q=80',
                },
            ]);
        }
    }
}
