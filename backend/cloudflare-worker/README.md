# RZX-Music YouTube Backend Proxy

Cloudflare Worker proxy for the Flutter app's existing endpoint:
`GET /api/youtube/search?query=...`

## Security and quota protection

- Store `YOUTUBE_API_KEY` as a Cloudflare **Secret**. Never put it in source code, Wrangler vars, Flutter, or GitHub.
- The per-IP Cloudflare `RATE_LIMITER` allows **10 requests per IP per 60 seconds** and returns HTTP `429` with `Retry-After: 60` when exceeded.
- A SQLite-backed Cloudflare Durable Object (`QUOTA_GUARD`) atomically reserves requests against one shared daily budget before any YouTube API call. It is shared by all clients and fails closed with HTTP `503` if unavailable.
- `DAILY_SEARCH_BUDGET` defaults to **80** requests per quota day. This leaves a safety margin below YouTube's documented default of 100 `search.list` calls per day. **Verify the actual Search Queries quota for your Google Cloud project** and lower this setting if the project's cap is lower or other clients use the same key. Increase it only after confirming the real quota and reserving capacity for other usage.
- The daily counter resets according to `America/Los_Angeles` calendar date, matching YouTube's documented midnight Pacific Time quota reset. Requests reserved by the Worker remain counted even if YouTube later returns an error; this is intentionally conservative.
- The Durable Object uses SQLite storage and a single atomic UPSERT, so simultaneous requests cannot overrun the configured daily budget.
- Production uses only the `YOUTUBE_API_KEY` secret. Preview sets `DEPLOYMENT_ENV=preview` and the Worker will use only `PREVIEW_YOUTUBE_API_KEY`; it never falls back to the production key. If the separate Preview secret is absent, Preview search returns HTTP `503` without calling YouTube.
- Cloudflare's per-IP rate limiting is approximate and data-center-local; it is an additional abuse-reduction layer, not the global quota control.
- CORS is not authentication. The public `workers.dev` endpoint can still be called by non-browser clients; the per-IP limiter and shared daily budget limit abuse but do not identify individual app users.
- Upstream YouTube `403` responses are mapped to `429`; other upstream failures are mapped to `502` without exposing upstream details.
- This Worker returns YouTube search metadata only.
- Playback must use an authorized YouTube embedded player. Do not download, extract, cache, or separately play YouTube media.

## Cloudflare setup (iPhone browser)

1. Sign in at https://dash.cloudflare.com/ and open **Workers & Pages**.
2. Open the existing Worker named `rzx-music`.
3. Confirm its Git integration uses repository `Ryzxxy8/RZX-Music` and root directory `backend/cloudflare-worker`.
4. Keep the production deployment branch unchanged until the PR is reviewed and merged deliberately.
5. In **Settings → Variables and Secrets**, confirm `YOUTUBE_API_KEY` is stored as a **Secret** for production. If Preview search is needed, configure a separate `PREVIEW_YOUTUBE_API_KEY` secret using a separate Google Cloud project/key with its own quota. Never reuse the production key for Preview.
6. Confirm `DAILY_SEARCH_BUDGET` is set to a safe value for the actual Google Cloud Search Queries quota. Wrangler's committed default is 80.
7. The `RATE_LIMITER` and `QUOTA_GUARD` bindings and SQLite Durable Object migration are declared in `wrangler.jsonc`. Preview uses isolated rate-limit and Durable Object resources, a five-request daily budget, and a separate optional API secret. The runtime-only Durable Object class is in `src/index.js`; the request handler is isolated in `src/worker.js` so Node tests can run without Cloudflare runtime modules.
8. Deploy the feature branch only to a preview/staging environment if available. Do not change production deployment settings just to test this PR.

## Flutter configuration

After deployment, copy the Worker URL (for example, `https://rzx-music.<your-subdomain>.workers.dev`). Configure the Flutter build with:

```sh
flutter run --dart-define=RZX_API_BASE_URL=https://YOUR-WORKER-URL
```

The Flutter repository appends `/api/youtube/search` itself. Do not add that path to `RZX_API_BASE_URL`.

## Test

From this directory:

```sh
npm ci
npm test
npx wrangler deploy --dry-run
```

Open this URL in a browser, replacing the host and query:

```
https://YOUR-WORKER-URL/api/youtube/search?query=lofi
```

Expected response shape:

```json
{
  "items": [
    {
      "videoId": "VIDEO_ID",
      "title": "Video title",
      "channelTitle": "Channel name",
      "thumbnailUrl": "https://...",
      "publishedAt": "2026-01-01T00:00:00Z"
    }
  ]
}
```

A successful response confirms metadata search only, not playback integration.
