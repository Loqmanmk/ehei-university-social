import { randomUUID } from 'node:crypto';
import { NextFunction, Request, Response } from 'express';

type Bucket = { count: number; resetAt: number };

export class HttpSecurityMiddleware {
  private readonly buckets = new Map<string, Bucket>();

  use(request: Request, response: Response, next: NextFunction): void {
    const requestId = request.header('x-request-id')?.slice(0, 100) ?? randomUUID();
    response.setHeader('x-request-id', requestId);
    response.setHeader('x-content-type-options', 'nosniff');
    response.setHeader('x-frame-options', 'DENY');
    response.setHeader('referrer-policy', 'no-referrer');
    response.setHeader('permissions-policy', 'camera=(), microphone=(), geolocation=()');
    response.setHeader('cache-control', 'no-store');

    if (process.env.NODE_ENV === 'production') {
      response.setHeader(
        'strict-transport-security',
        'max-age=31536000; includeSubDomains',
      );
    }

    const origin = request.header('origin');
    const allowedOrigins = (process.env.CORS_ORIGINS ?? '')
      .split(',')
      .map((value) => value.trim())
      .filter(Boolean);
    if (origin && allowedOrigins.includes(origin)) {
      response.setHeader('access-control-allow-origin', origin);
      response.setHeader('access-control-allow-credentials', 'true');
      response.setHeader('vary', 'Origin');
    }

    if (request.method === 'OPTIONS') {
      response.setHeader(
        'access-control-allow-methods',
        'GET,HEAD,POST,PUT,PATCH,DELETE,OPTIONS',
      );
      response.setHeader(
        'access-control-allow-headers',
        'Authorization,Content-Type,X-Request-Id',
      );
      response.status(204).end();
      return;
    }

    const now = Date.now();
    const key = `${request.ip}:${request.path.startsWith('/admin') ? 'admin' : 'api'}`;
    const limit = request.path.startsWith('/admin') ? 60 : 120;
    const current = this.buckets.get(key);
    const bucket = !current || current.resetAt <= now
      ? { count: 0, resetAt: now + 60_000 }
      : current;
    bucket.count += 1;
    this.buckets.set(key, bucket);
    if (this.buckets.size > 10_000) {
      for (const [bucketKey, value] of this.buckets) {
        if (value.resetAt <= now) this.buckets.delete(bucketKey);
      }
    }
    if (bucket.count > limit) {
      response.setHeader('retry-after', Math.ceil((bucket.resetAt - now) / 1000));
      response.status(429).json({ statusCode: 429, message: 'Too many requests' });
      return;
    }
    next();
  }
}
