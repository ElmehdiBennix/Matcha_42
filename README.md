# Matcha_42

Because love, too, can be industrialized.

## Tech stack

| Layer | Technology | Why |
|---|---|---|
| Language | TypeScript | Strict typing across API and web |
| Backend | Express 5 | Minimal micro-framework |
| Database | PostgreSQL 16 + `pg` | Raw SQL, repository pattern, no ORM |
| Frontend | React + Vite | Separate SPA, mobile-friendly layout |
| Styling | Tailwind CSS (planned) | Responsive UI |
| Realtime | Socket.io (planned) | Chat and notifications |
| Validation | Zod | Request/environment schema validation |
| Ops | Docker Compose, Nginx, Make | Reproducible local and production workflow |
| Dev secrets | sops/age (`.env` only) | Optional encrypted development env; production uses server/orchestrator secrets |

## Quick start

```bash
make bootstrap    # copy .env.example -> .env and enable Git hooks
make install      # install API and web dependencies
make up           # build and start the development stack
make verify       # run the same checks as CI
make down         # stop the stack
```

Endpoints: frontend `http://localhost:5173`, API `http://localhost:3000`, PostgreSQL `localhost:5432`. Development ports bind to loopback only.

## Documentation

- [AGENTS.md](AGENTS.md) — agent/contributor rules and commands
- [CONTRIBUTING.md](CONTRIBUTING.md) — Git and PR workflow
- [SECURITY.md](SECURITY.md) — mandatory security requirements
- [Docs/Conventions.md](Docs/Conventions.md) — coding patterns
- [Docs/Workflow.md](Docs/Workflow.md) — branch, PR, CI, release, and production flow
- [Docs/Deployment.md](Docs/Deployment.md) — production release and server operations
- [Docs/ROADMAP.md](Docs/ROADMAP.md) — implementation phases
