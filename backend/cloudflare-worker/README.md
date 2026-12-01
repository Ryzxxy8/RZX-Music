# RZX-Music YouTube Backend Proxy

Cloudflare Worker proxy for the Flutter app's existing endpoint:
`GET /api/youtube/search?query=...`

## Security

- Set `YOUTUBE_API_KEY` as a Cloudflare **Secret**. Never put it in source code, Wrangler vars, Flutter, or GitHub.
- Cloudflare's `RATE_LIMITER` binding allows at most **30 requests per client IP per 60-second period** before the Worker returns HTTP `429` with `Retry-After: 60`.
- The Worker fails closed with HTTP `503` if the rate-limit binding or Cloudflare client IP header is unavailable. Requests rejected by the limiter are not forwarded to YouTube.
- Cloudflare's rate limiting is approximate and data-center-local; it is an abuse-reduction control, not a strict global quota or authentication system. Review usage and configure a YouTube API quota limit in Google Cloud as an additional safeguard.
- CORS is not authentication. The public endpoint can still be called by non-browser clients; rate limiting helps reduce abuse.
- This Worker returns YouTube search metadata only.
- Playback must use an authorized YouTube embedded player. Do not download, extract, cache, or separately play YouTube media.
- The endpoint validates query length and does not expose upstream API error details.

## Cloudflare setup (iPhone browser)

1. Sign in at https://dash.cloudflare.com/ and open **Workers & Pages**.
2. Open the existing Worker named `rzx-music`.
3. Confirm its Git integration uses repository `Ryzxxy8/RZX-Music` and root directory `backend/cloudflare-worker`.
4. Keep the production deployment branch unchanged until the PR is reviewed and merged deliberately.
5. In **Settings → Variables and Secrets**, confirm `YOUTUBE_API_KEY` is stored as a **Secret**.
6. The `RATE_LIMITER` binding is declared in `wrangler.jsonc`; Wrangler provisions/configures it during deployment.
7. Deploy the feature branch only to a preview/staging environment if available. Do not change production deployment settings just to test this PR.

## Flutter configuration

After deployment, copy the Worker URL (for example, `https://rzx-music.<your-subdomain>.workers.dev`). Configure the Flutter build with:

```sh
flutter run --dart-define=RZX_API_BASE_URL=https://YOUR-WORKER-URL
```

The Flutter repository appends `/api/youtube/search` itself. Do not add that path to `RZX_API_BASE_URL`.

## Test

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
