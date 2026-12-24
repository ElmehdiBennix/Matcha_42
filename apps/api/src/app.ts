import cors from "cors";
import express, { type NextFunction, type Request, type Response } from "express";
import helmet from "helmet";

export interface AppOptions {
  version?: string;
  revision?: string;
  corsOrigin?: string;
}

export function createApp(options: AppOptions = {}): express.Express {
  const version = options.version ?? process.env.APP_VERSION ?? "dev";
  const revision = options.revision ?? process.env.APP_REVISION ?? "unknown";
  const corsOrigin = options.corsOrigin ?? process.env.CORS_ORIGIN ?? "http://localhost:8080";

  const app = express();
  app.disable("x-powered-by");
  app.use(helmet());
  app.use(cors({ origin: corsOrigin, credentials: true }));
  app.use(express.json({ limit: "1mb" }));

  const health = (_req: Request, res: Response) => {
    res.json({ status: "ok", version, revision });
  };

  app.get("/health", health);
  app.get("/api/health", health);

  app.use((_req: Request, res: Response) => {
    res.status(404).json({ error: "Not Found" });
  });

  app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
    console.error(err);
    res.status(500).json({ error: "Internal Server Error" });
  });

  return app;
}
