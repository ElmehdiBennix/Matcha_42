import { useEffect, useState } from "react";

interface HealthResponse {
  status: string;
  version: string;
  revision: string;
}

export function App() {
  const [health, setHealth] = useState<HealthResponse | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;

    async function loadHealth() {
      try {
        const response = await fetch("/api/health");
        if (!response.ok) {
          throw new Error(`HTTP ${response.status}`);
        }
        const payload = (await response.json()) as HealthResponse;
        if (!cancelled) {
          setHealth(payload);
        }
      } catch {
        if (!cancelled) {
          setError("API unavailable");
        }
      }
    }

    void loadHealth();
    return () => {
      cancelled = true;
    };
  }, []);

  return (
    <main>
      <h1>Matcha</h1>
      <p>Because love, too, can be industrialized.</p>
      <section aria-live="polite">
        {health ? (
          <p>
            API: {health.status} (v{health.version})
          </p>
        ) : null}
        {error ? <p role="alert">{error}</p> : null}
        {!health && !error ? <p>Connecting to API...</p> : null}
      </section>
    </main>
  );
}
