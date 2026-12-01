import { DurableObject } from "cloudflare:workers";
import worker from "./worker.js";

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

export default worker;
