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

    // Cloudflare's Rate Limiting binding is enforced before any YouTube API call.
    // Fail closed if the binding or client IP is unavailable.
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
        // Do not forward upstream details: they may expose configuration information.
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
