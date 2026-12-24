import "dotenv/config";
import { createApp } from "./app.js";
import { loadEnv } from "./config/env.js";

const env = loadEnv();
const app = createApp({
  version: env.APP_VERSION,
  revision: env.APP_REVISION,
  corsOrigin: env.CORS_ORIGIN,
});

app.listen(env.PORT, () => {
  console.log(`Matcha API listening on port ${env.PORT} (${env.APP_VERSION})`);
});
