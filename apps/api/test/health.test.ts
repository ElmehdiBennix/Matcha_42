import request from "supertest";
import { describe, expect, it } from "vitest";
import { createApp } from "../src/app.js";

describe("API", () => {
  const app = createApp({
    version: "test",
    revision: "abc1234",
    corsOrigin: "http://localhost:5173",
  });

  it("serves health metadata", async () => {
    const response = await request(app).get("/health").expect(200);

    expect(response.body).toEqual({ status: "ok", version: "test", revision: "abc1234" });
  });

  it("serves health metadata under /api/health", async () => {
    const response = await request(app).get("/api/health").expect(200);

    expect(response.body).toEqual({ status: "ok", version: "test", revision: "abc1234" });
  });

  it("returns JSON 404 for unknown routes", async () => {
    const response = await request(app).get("/missing").expect(404);

    expect(response.body).toEqual({ error: "Not Found" });
  });
});
