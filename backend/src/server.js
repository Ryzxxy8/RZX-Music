import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';

const app = express();
const PORT = Number(process.env.PORT) || 3000;
const YOUTUBE_API_KEY = process.env.YOUTUBE_API_KEY;
const YOUTUBE_API_URL = 'https://www.googleapis.com/youtube/v3/search';

app.disable('x-powered-by');
app.use(helmet());

const allowedOrigins = (process.env.CORS_ORIGINS || '')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use(cors({
  origin(origin, callback) {
    // Native mobile requests may not send an Origin header.
    if (!origin || allowedOrigins.length === 0 || allowedOrigins.includes(origin)) {
      return callback(null, true);
    }
    return callback(new Error('Origin not allowed'));
  },
  methods: ['GET'],
  allowedHeaders: ['Accept', 'Content-Type'],
}));

app.use(express.json({ limit: '10kb' }));

const searchLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 30,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Too many search requests. Please try again shortly.' },
});

app.get('/health', (_req, res) => {
  res.status(200).json({
    ok: true,
    service: 'RZX-Music YouTube Proxy',
    configured: Boolean(YOUTUBE_API_KEY),
  });
});

app.get('/api/youtube/search', searchLimiter, async (req, res) => {
  if (!YOUTUBE_API_KEY) {
    return res.status(503).json({ error: 'YouTube search is not configured.' });
  }

  const query = typeof req.query.query === 'string' ? req.query.query.trim() : '';
  if (!query) {
    return res.status(400).json({ error: 'A search query is required.' });
  }
  if (query.length > 100) {
    return res.status(400).json({ error: 'Search query must be 100 characters or fewer.' });
  }

  try {
    const url = new URL(YOUTUBE_API_URL);
    url.search = new URLSearchParams({
      key: YOUTUBE_API_KEY,
      part: 'snippet',
      type: 'video',
      maxResults: '20',
      q: query,
      safeSearch: 'moderate',
    }).toString();

    const upstream = await fetch(url, {
      headers: { Accept: 'application/json' },
      signal: AbortSignal.timeout(10000),
    });

    const payload = await upstream.json();

    if (!upstream.ok) {
      // Do not return upstream details or credentials to the client.
      console.error('YouTube API request failed:', upstream.status, payload?.error?.code);
      return res.status(upstream.status === 403 ? 503 : 502).json({
        error: 'YouTube search is temporarily unavailable.',
      });
    }

    const items = (Array.isArray(payload.items) ? payload.items : [])
      .filter((item) => item?.id?.videoId && item?.snippet)
      .map((item) => {
        const thumbnails = item.snippet.thumbnails || {};
        const thumbnail = thumbnails.high || thumbnails.medium || thumbnails.default;
        return {
          videoId: item.id.videoId,
          title: item.snippet.title || '',
          channelTitle: item.snippet.channelTitle || '',
          thumbnailUrl: thumbnail?.url || '',
          publishedAt: item.snippet.publishedAt || null,
        };
      })
      .filter((item) => item.thumbnailUrl);

    return res.status(200).json({ items });
  } catch (error) {
    console.error('YouTube search proxy error:', error?.name || 'UnknownError');
    return res.status(502).json({ error: 'Could not complete YouTube search.' });
  }
});

app.use((req, res) => {
  res.status(404).json({ error: 'Route not found.' });
});

app.use((error, _req, res, _next) => {
  if (error?.message === 'Origin not allowed') {
    return res.status(403).json({ error: 'Origin not allowed.' });
  }
  console.error('Unhandled server error:', error?.name || 'UnknownError');
  return res.status(500).json({ error: 'Internal server error.' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`RZX-Music YouTube Proxy listening on port ${PORT}`);
});
