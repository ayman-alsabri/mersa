import { Controller, Get } from '@nestjs/common';

@Controller()
export class AppController {
  @Get()
  getRoot(): string {
    return 'Mersa API';
  }

  @Get('health')
  getHealth() {
    return {
      status: 'ok',
      name: 'mersa_api',
      time: new Date().toISOString(),
    };
  }
}
