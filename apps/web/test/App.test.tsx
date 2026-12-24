import { render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { App } from "../src/App";

afterEach(() => {
  vi.unstubAllGlobals();
});

describe("App", () => {
  it("renders the application heading and API status", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue({
        ok: true,
        json: async () => ({ status: "ok", version: "test", revision: "abc1234" }),
      }),
    );

    render(<App />);

    expect(screen.getByRole("heading", { name: "Matcha" })).toBeInTheDocument();
    expect(await screen.findByText("API: ok (vtest)")).toBeInTheDocument();
  });
});
