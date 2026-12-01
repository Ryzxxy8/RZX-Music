import { DurableObject } from "cloudflare:workers";

const getPacificQuotaDate = (date = new Date()) => {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone: "America/Los_Angeles",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const values = Object.fromEntries(parts.map(({ type, value }) => [type, value]));
  return `${values.year}-${values.month}-${values.day}`;
};

export class QuotaGuard extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.ctx.storage.sql.exec(`
      CREATE TABLE IF NOT EXISTS daily_search_usage (
        quota_date TEXT PRIMARY KEY,
        request_count INTEGER NOT NULL
      )
    `);
  }

  async consume(quotaDate, limit) {
    // This single SQLite UPSERT is atomic. All callers share one named object.
    const rows = this.ctx.storage.sql.exec(
      `INSERT INTO daily_search_usage (quota_date, request_count)
       VALUES (?, 1)
       ON CONFLICT(quota_date) DO UPDATE
       SET request_count = request_count + 1
       WHERE request_count < ?
       RETURNING request_count`,
      quotaDate,
      limit
    ).toArray();

    // Keep the single current quota day; the previous day's row is no longer needed.
    this.ctx.storage.sql.exec(
      "DELETE FROM daily_search_usage WHERE quota_date < ?",
      quotaDate
    );

    if (rows.length > 0) {
      return { allowed: true, used: rows[0].request_count };
    }

    const current = this.ctx.storage.sql.exec(
      "SELECT request_count FROM daily_search_usage WHERE quota_date = ?",
      quotaDate
    ).toArray();
    return {
      allowed: false,
      used: current.length ? current[0].request_count : limit,
    };
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const origin = request.headers.get("Origin") || "*";

    const corsHeaders = {
      "Access-Control-Allow-Origin": origin,
      "Access-Control-Allow-Methods": "GET, OPTIONS",
      "Access-Control-Allow-Headers": "Accept, Content-Type",
      "Vary": "Origin",
    };

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    const json = (body, status = 200, extraHeaders = {}) =>
      new Response(JSON.stringify(body), {
        status,
        headers: {
          "Content-Type": "application/json; charset=utf-8",
          "Cache-Control": "no-store",
          ...corsHeaders,
          ...extraHeaders,
        },
      });

    if (request.method !== "GET") {
      return json({ error: "Method not allowed." }, 405, { Allow: "GET, OPTIONS" });
    }

    if (url.pathname !== "/api/youtube/search") {
      return json({ error: "Not found." }, 404);
    }

    const query = (url.searchParams.get("query") || "").trim();
    if (query.length < 1 || query.length > 100) {
      return json({ error: "Query must contain between 1 and 100 characters." }, 400);
    }

    if (!env.YOUTUBE_API_KEY) {
      return json({ error: "Search service is not configured." }, 503);
    }

    // Cloudflare's per-IP limiter is an abuse-reduction layer, not a global quota.
    const clientIp = request.headers.get("CF-Connecting-IP");
    if (!env.RATE_LIMITER || !clientIp) {
      return json({ error: "Search service is temporarily unavailable." }, 503);
    }

    try {
      const { success } = await env.RATE_LIMITER.limit({ key: clientIp });
      if (!success) {
        return json(
          { error: "Too many search requests. Please try again in a minute." },
          429,
          { "Retry-After": "60" }
        );
      }
    } catch (_) {
      return json({ error: "Search service is temporarily unavailable." }, 503);
    }

    // One globally shared SQLite Durable Object reserves quota before the upstream call.
    const configuredBudget = Number(env.DAILY_SEARCH_BUDGET || 80);
    if (!Number.isInteger(configuredBudget) || configuredBudget < 1 || configuredBudget > 100) {
      return json({ error: "Search service quota is not configured safely." }, 503);
    }
    if (!env.QUOTA_GUARD) {
      return json({ error: "Search service is temporarily unavailable." }, 503);
    }

    try {
      const quotaGuard = env.QUOTA_GUARD.getByName("youtube-search-global");
      const quota = await quotaGuard.consume(getPacificQuotaDate(), configuredBudget);
      if (!quota.allowed) {
        return json(
          { error: "Daily YouTube search limit reached. Please try again after the quota reset." },
          429
        );
      }
    } catch (_) {
      // Fail closed: never call YouTube if the shared quota guard is unavailable.
      return json({ error: "Search service is temporarily unavailable." }, 503);
    }

    const youtubeUrl = new URL("https://www.googleapis.com/youtube/v3/search");
    youtubeUrl.search = new URLSearchParams({
      part: "snippet",
      type: "video",
      maxResults: "10",
      safeSearch: "moderate",
      q: query,
      key: env.YOUTUBE_API_KEY,
    }).toString();

    try {
      const upstream = await fetch(youtubeUrl.toString(), {
        headers: { Accept: "application/json" },
      });
      const payload = await upstream.json();

      if (!upstream.ok) {
        return json(
          { error: upstream.status === 403
              ? "YouTube API quota or access limit reached."
              : "YouTube search is temporarily unavailable." },
          upstream.status === 403 ? 429 : 502
        );
      }

      const items = Array.isArray(payload.items) ? payload.items : [];
      const results = items
        .filter((item) =>
          item?.id?.videoId &&
          item?.snippet?.title &&
          item?.snippet?.channelTitle
        )
        .map((item) => {
          const thumbnails = item.snippet.thumbnails || {};
          const thumbnail =
            thumbnails.high?.url ||
            thumbnails.medium?.url ||
            thumbnails.default?.url ||
            "";
          return {
            videoId: item.id.videoId,
            title: item.snippet.title,
            channelTitle: item.snippet.channelTitle,
            thumbnailUrl: thumbnail,
            publishedAt: item.snippet.publishedAt || null,
          };
        });

      return json({ items: results });
    } catch (_) {
      return json({ error: "Unable to reach YouTube. Please try again." }, 502);
    }
  },
};
