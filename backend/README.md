# RZX-Music YouTube Backend Proxy

A small Node.js service that keeps the YouTube Data API key on the server and exposes search metadata to the Flutter app.

## Endpoints

- `GET /health` — service health and whether the API key is configured.
- `GET /api/youtube/search?query=...` — returns up to 20 YouTube video search metadata items.

The search response matches the Flutter app's `YouTubeVideo.fromJson` model:
`videoId`, `title`, `channelTitle`, `thumbnailUrl`, and `publishedAt`.

## Local development

Requires Node.js 20 or later.

```sh
cd backend
npm install
YOUTUBE_API_KEY=your_key npm start
```

Do not commit a real API key. Set it as a Railway service variable named `YOUTUBE_API_KEY`.

## Railway

Deploy this repository from branch `feature/youtube-backend-proxy` and set the service Root Directory to `/backend`. Railway provides `PORT` automatically.

Required variable:
- `YOUTUBE_API_KEY`

Optional variable:
- `CORS_ORIGINS` — comma-separated allowed web origins. Native mobile requests without an Origin header are allowed.

Health check path: `/health`.

## Security and usage

- The API key is never sent to the Flutter client.
- Search requests are limited to 30 per minute per client IP.
- Search input is required and limited to 100 characters.
- The proxy returns metadata only. Playback must use YouTube's supported embedded player; this service does not download or extract media.
