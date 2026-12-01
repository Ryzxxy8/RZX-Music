import test from "node:test";
import assert from "node:assert/strict";
import worker, { getPacificQuotaDate } from "../src/worker.js";

const makeRequest = (url, headers = {}) =>
  new Request(url, { headers: { "CF-Connecting-IP": "203.0.113.10", ...headers } });

const makeEnv = ({
  limit = async () => ({ success: true }),
  consume = async () => ({ allowed: true, used: 1 }),
  budget = "80",
  deploymentEnv = "production",
  previewKey,
} = {}) => ({
  YOUTUBE_API_KEY: "production-test-key",
  PREVIEW_YOUTUBE_API_KEY: previewKey,
  DEPLOYMENT_ENV: deploymentEnv,
  DAILY_SEARCH_BUDGET: budget,
  RATE_LIMITER: { limit },
  QUOTA_GUARD: { getByName: (name) => {
    assert.equal(name, "youtube-search-global");
    return { consume };
  } },
});

test("uses the Pacific calendar date for YouTube quota reset", () => {
  // 2026-12-02 07:30 UTC is 2026-12-01 23:30 in Los Angeles.
  assert.equal(getPacificQuotaDate(new Date("2026-12-02T07:30:00.000Z")), "2026-12-01");
  assert.equal(getPacificQuotaDate(new Date("2026-12-02T08:30:00.000Z")), "2026-12-02");
});

test("does not fall back to the production API key in Preview", async () => {
  let upstreamCalls = 0;
  const originalFetch = globalThis.fetch;
  globalThis.fetch = async () => {
    upstreamCalls += 1;
    return new Response(JSON.stringify({ items: [] }), { status: 200 });
  };
  try {
    const response = await worker.fetch(
      makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
      makeEnv({ deploymentEnv: "preview" })
    );
    assert.equal(response.status, 503);
    assert.equal(upstreamCalls, 0);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("Preview uses only its separately configured API key", async () => {
  let requestedUrl;
  const originalFetch = globalThis.fetch;
  globalThis.fetch = async (url) => {
    requestedUrl = new URL(url);
    return new Response(JSON.stringify({ items: [] }), { status: 200 });
  };
  try {
    const response = await worker.fetch(
      makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
      makeEnv({ deploymentEnv: "preview", previewKey: "preview-only-key" })
    );
    assert.equal(response.status, 200);
    assert.equal(requestedUrl.searchParams.get("key"), "preview-only-key");
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("returns 429 and does not call YouTube when the client is rate limited", async () => {
  const originalFetch = globalThis.fetch;
  let upstreamCalls = 0;
  globalThis.fetch = async () => {
    upstreamCalls += 1;
    throw new Error("YouTube must not be called");
  };
  try {
    const response = await worker.fetch(
      makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
      makeEnv({ limit: async ({ key }) => {
        assert.equal(key, "203.0.113.10");
        return { success: false };
      } })
    );
    assert.equal(response.status, 429);
    assert.equal(response.headers.get("Retry-After"), "60");
    assert.equal(upstreamCalls, 0);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("returns 429 and does not call YouTube when the shared daily budget is exhausted", async () => {
  const originalFetch = globalThis.fetch;
  let upstreamCalls = 0;
  globalThis.fetch = async () => {
    upstreamCalls += 1;
    throw new Error("YouTube must not be called");
  };
  try {
    const response = await worker.fetch(
      makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
      makeEnv({ consume: async () => ({ allowed: false, used: 80 }) })
    );
    assert.equal(response.status, 429);
    assert.equal(upstreamCalls, 0);
    assert.match((await response.json()).error, /Daily YouTube search limit/);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("fails closed when the shared quota guard is missing", async () => {
  const env = makeEnv();
  delete env.QUOTA_GUARD;
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    env
  );
  assert.equal(response.status, 503);
});

test("fails closed when the shared quota guard throws", async () => {
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    makeEnv({ consume: async () => { throw new Error("storage unavailable"); } })
  );
  assert.equal(response.status, 503);
});

test("rejects an unsafe daily budget configuration before calling YouTube", async () => {
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    makeEnv({ budget: "1000" })
  );
  assert.equal(response.status, 503);
});

test("returns 503 and fails closed if the rate-limit binding is missing", async () => {
  const env = makeEnv();
  delete env.RATE_LIMITER;
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    env
  );
  assert.equal(response.status, 503);
});

test("returns 503 if the rate-limit binding throws", async () => {
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    makeEnv({ limit: async () => { throw new Error("binding unavailable"); } })
  );
  assert.equal(response.status, 503);
});

test("does not rate-limit invalid queries", async () => {
  let limitCalls = 0;
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query="),
    makeEnv({ limit: async () => {
      limitCalls += 1;
      return { success: true };
    } })
  );
  assert.equal(response.status, 400);
  assert.equal(limitCalls, 0);
});

test("reserves daily quota before forwarding to YouTube", async () => {
  const originalFetch = globalThis.fetch;
  const order = [];
  globalThis.fetch = async () => {
    order.push("youtube");
    return new Response(JSON.stringify({ items: [] }), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  };
  try {
    const response = await worker.fetch(
      makeRequest("https://example.workers.dev/api/youtube/search?query=lofi"),
      makeEnv({ consume: async (_date, budget) => {
        order.push("quota");
        assert.equal(budget, 80);
        return { allowed: true, used: 1 };
      } })
    );
    assert.equal(response.status, 200);
    assert.deepEqual(order, ["quota", "youtube"]);
  } finally {
    globalThis.fetch = originalFetch;
  }
});
