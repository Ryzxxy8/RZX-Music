import test from "node:test";
import assert from "node:assert/strict";
import worker from "../src/index.js";

const makeRequest = (url, headers = {}) =>
  new Request(url, { headers: { "CF-Connecting-IP": "203.0.113.10", ...headers } });

const makeEnv = (limit = async () => ({ success: true })) => ({
  YOUTUBE_API_KEY: "test-key",
  RATE_LIMITER: { limit },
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
      makeEnv(async ({ key }) => {
        assert.equal(key, "203.0.113.10");
        return { success: false };
      })
    );

    assert.equal(response.status, 429);
    assert.equal(response.headers.get("Retry-After"), "60");
    assert.equal(upstreamCalls, 0);
    assert.match((await response.json()).error, /Too many/);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("returns 503 and fails closed if the rate-limit binding is missing", async () => {
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    { YOUTUBE_API_KEY: "test-key" }
  );

  assert.equal(response.status, 503);
});

test("returns 503 if the rate-limit binding throws", async () => {
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query=test"),
    makeEnv(async () => {
      throw new Error("binding unavailable");
    })
  );

  assert.equal(response.status, 503);
});

test("does not rate-limit invalid queries", async () => {
  let limitCalls = 0;
  const response = await worker.fetch(
    makeRequest("https://example.workers.dev/api/youtube/search?query="),
    makeEnv(async () => {
      limitCalls += 1;
      return { success: true };
    })
  );

  assert.equal(response.status, 400);
  assert.equal(limitCalls, 0);
});
