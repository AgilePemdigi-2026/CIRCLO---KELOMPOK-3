const DEFAULT_WINDOW_MS = 60_000;
const buckets = new Map();

export function clientIp(request) {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) {
    const first = forwarded.split(",")[0].trim();
    if (first) return first;
  }
  return request.headers.get("x-real-ip")?.trim() || "unknown";
}

export function isRateLimited(key, max = 30, windowMs = DEFAULT_WINDOW_MS) {
  const now = Date.now();
  const cutoff = now - windowMs;
  const hits = (buckets.get(key) || []).filter((time) => time > cutoff);

  if (hits.length >= max) {
    buckets.set(key, hits);
    return true;
  }

  hits.push(now);
  buckets.set(key, hits);

  if (buckets.size > 1000) {
    for (const [bucketKey, bucketHits] of buckets) {
      if (!bucketHits.some((time) => time > cutoff)) {
        buckets.delete(bucketKey);
      }
    }
  }

  return false;
}
