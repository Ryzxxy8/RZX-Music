# RZX-Music YouTube Backend Proxy

Cloudflare Worker proxy for the Flutter app's existing endpoint:
`GET /api/youtube/search?query=...`

## Security

- Set `YOUTUBE_API_KEY` as a Cloudflare **Secret**. Never put it in source code, Wrangler vars, Flutter, or GitHub.
- This Worker returns YouTube search metadata only.
- Playback must use an authorized YouTube embedded player. Do not download, extract, cache, or separately play YouTube media.
- The endpoint validates query length and does not expose upstream API error details.
- Add stricter origin allowlisting and rate limiting before a public production launch.

## Cloudflare setup (iPhone browser)

1. Sign in at https://dash.cloudflare.com/ and open **Workers & Pages**.
2. Create a Worker named `rzx-music-youtube-proxy` if one does not exist.
3. Connect GitHub repository `Ryzxxy8/RZX-Music` and select branch `feature/youtube-search`.
4. Set the Worker root directory to `backend/cloudflare-worker`.
5. Configure the build/deploy command as `npx wrangler deploy` (no separate build command needed).
6. In the Worker, open **Settings → Variables and Secrets → Add**.
7. Choose **Secret**, set the variable name to `YOUTUBE_API_KEY`, paste the YouTube Data API v3 key, and save.
8. Deploy the Worker. Cloudflare hides Secret values after saving.

Do not configure `main` as the deployment branch. Keep this Worker connected to `feature/youtube-search` until search is verified.

## Flutter configuration

After deployment, copy the Worker URL (for example, `https://rzx-music-youtube-proxy.<your-subdomain>.workers.dev`). Configure the Flutter build with:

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
