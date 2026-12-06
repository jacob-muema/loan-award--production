import './load-env';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import * as express from 'express';
import type { NextFunction, Request, Response } from 'express';
import * as fs from 'fs';
import * as path from 'path';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  const uploadDir = path.resolve(process.env.UPLOAD_DIR || './uploads');
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }

  const allowedOrigins = (process.env.CORS_ORIGIN || 'http://localhost:5173')
    .split(',')
    .map((origin) => origin.trim().replace(/\/+$/, ''))
    .filter(Boolean);

  app.enableCors({
    origin: allowedOrigins,
    credentials: true,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.setGlobalPrefix('api');

  const clientDistCandidates = [
    process.env.CLIENT_DIST_DIR,
    path.resolve(__dirname, '..', '..', 'client', 'dist'),
    path.resolve(__dirname, '..', '..', '..', 'client', 'dist'),
    path.resolve(process.cwd(), '..', 'client', 'dist'),
  ].filter((candidate): candidate is string => Boolean(candidate));

  const clientDistDir = path.resolve(
    clientDistCandidates.find((dir) =>
      fs.existsSync(path.join(dir, 'index.html')),
    ) || clientDistCandidates[0],
  );
  const indexHtmlPath = path.join(clientDistDir, 'index.html');

  if (fs.existsSync(indexHtmlPath)) {
    app.use(express.static(clientDistDir));
    app.use((req: Request, res: Response, next: NextFunction) => {
      if (
        req.method !== 'GET' ||
        req.path === '/api' ||
        req.path.startsWith('/api/') ||
        req.path.startsWith('/assets/')
      ) {
        return next();
      }
      return res.sendFile(indexHtmlPath);
    });
  }

  const port = Number(process.env.PORT) || 3000;
  await app.listen(port);
  console.log(`Loan Award API running on http://localhost:${port}/api`);
}

bootstrap();
