import { Controller, Post, UploadedFile, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { Request } from 'express';
import { diskStorage } from 'multer';
import { join } from 'path';

function filename(_req: Request, file: Express.Multer.File, cb: (err: Error | null, filename: string) => void) {
    const name = `${Date.now()}-${file.originalname}`.replace(/\s+/g, '-');
    cb(null, name);
}

@Controller()
export class UploadsController {
    @Post('uploads')
    @UseInterceptors(
        FileInterceptor('file', {
            storage: diskStorage({
                destination: join(__dirname, '..', '..', '..', 'uploads'),
                filename,
            }),
        }),
    )
    upload(@UploadedFile() file: Express.Multer.File) {
        const url = `/uploads/${file.filename}`;
        return { url };
    }
}
