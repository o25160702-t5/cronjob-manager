# Implementation & Operations Plan

This repository now provides script-first operations for local test, CI, and production preparation.

## What is implemented against `docs/SPEC-PLAN.md`

- Backend Fastify API for resources, taxonomy, cronjob management, executor, queue, and logs.
- RTDB abstraction with in-memory mode for CI/emulator tests and Firebase REST mode for production.
- Executor handlers in `backend/handlers`, with whitelist/timeout/logging controls.
- Fake cronjob.org emulator coverage in backend integration/smoke tests.
- Frontend proxy route that injects `x-api-secret` server-side so browser code does not receive provider credentials.
- GitHub Actions and Azure Pipelines definitions that install, typecheck, test, and build backend/frontend.
- A single shared root ENV example for same-machine backend/frontend deployment.

## One-command local verification

```bash
cd backend
npm ci
RTDB_MODE=memory API_SECRET=test-secret npm test
npm run build

cd ../frontend
npm ci
BACKEND_URL=http://localhost:8080 API_SECRET=test-secret npm run build
```

## CI/CD setup checklist

1. Copy the shared root `.env.production.example` into the target secret manager or to repo-root `.env` on the deployment machine.
2. Generate strong values for `API_SECRET` and `SECRET_ENCRYPTION_KEY`.
3. Encode Firebase service account JSON with `base64 -w0 service-account.json` and set `FIREBASE_SERVICE_ACCOUNT`.
4. Run `./scripts/print-secret-commands.sh` to print exact GitHub/Azure secret commands.
5. Push to `main` or open a pull request; `.github/workflows/ci.yml` and `azure-pipelines.yml` run the same test/build gates.

## Emulator/smoke environment

The smoke suite uses `RTDB_MODE=memory` plus `backend/test/emulator/fakeCronjob.ts`, so it runs without Firebase or cronjob.org network access. Use:

```bash
cd backend
npm run test:smoke
```

## Shared ENV model

Backend and frontend now load the same repo-root `.env` by default. If a process manager stores the file elsewhere, set `SHARED_ENV_FILE=/absolute/path/to/.env` for both processes. Keep `BACKEND_URL`, `API_SECRET`, Firebase, RTDB, and executor values in that one file.

## Production deployment notes

- Keep `RTDB_MODE` empty in production.
- Prefer service account auth over `FIREBASE_AUTH_SECRET`.
- Set `EXEC_ALLOWED` to the explicit handler names allowed in production.
- Run only one queue consumer instance per queue path unless you intentionally shard paths.
