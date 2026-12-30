export interface RateLimiter {
  assert(key: string, limit: number, windowMs: number): void;
}

type Bucket = { count: number; resetAt: number };

export class MemoryRateLimiter implements RateLimiter {
  private readonly buckets = new Map<string, Bucket>();

  assert(key: string, limit: number, windowMs: number): void {
    const now = Date.now();
    const current = this.buckets.get(key);
    if (!current || current.resetAt <= now) {
      this.buckets.set(key, { count: 1, resetAt: now + windowMs });
      return;
    }
    if (current.count >= limit) {
      const error = new Error('Demasiados intentos. Espera unos minutos.');
      (error as Error & { status: number }).status = 429;
      throw error;
    }
    current.count += 1;
  }
}

let limiter: RateLimiter = new MemoryRateLimiter();

export function setRateLimiter(next: RateLimiter): void {
  limiter = next;
}

export function assertRateLimit(
  key: string,
  limit: number,
  windowMs: number,
): void {
  limiter.assert(key, limit, windowMs);
}
