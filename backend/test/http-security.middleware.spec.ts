import { HttpSecurityMiddleware } from '../src/common/http-security.middleware';

describe('HttpSecurityMiddleware', () => {
  it('adds request correlation and security headers', () => {
    const middleware = new HttpSecurityMiddleware();
    const headers = new Map<string, string>();
    const response = {
      setHeader: (name: string, value: string) => headers.set(name, value),
      status: () => response,
      json: jest.fn(),
      end: jest.fn(),
    } as never;
    const request = {
      method: 'GET',
      path: '/health',
      ip: '127.0.0.1',
      header: (name: string) => name === 'origin' ? undefined : undefined,
    } as never;
    const next = jest.fn();

    middleware.use(request, response, next);

    expect(headers.get('x-request-id')).toBeTruthy();
    expect(headers.get('x-content-type-options')).toBe('nosniff');
    expect(headers.get('x-frame-options')).toBe('DENY');
    expect(next).toHaveBeenCalledTimes(1);
  });

  it('returns 429 after the API limit is exceeded', () => {
    const middleware = new HttpSecurityMiddleware();
    const responseMock = {
      setHeader: jest.fn(),
      status: jest.fn().mockReturnThis(),
      json: jest.fn(),
      end: jest.fn(),
    };
    const response = responseMock as never;
    const request = {
      method: 'GET',
      path: '/api',
      ip: '127.0.0.2',
      header: () => undefined,
    } as never;
    const next = jest.fn();

    for (let index = 0; index < 121; index += 1) {
      middleware.use(request, response, next);
    }

    expect(responseMock.status).toHaveBeenCalledWith(429);
  });
});
