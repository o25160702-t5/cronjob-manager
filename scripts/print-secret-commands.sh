#!/usr/bin/env bash
set -euo pipefail

cat <<'HELP'
Set these CI/CD secrets before running production deployments.

GitHub Actions (requires gh CLI + repo access):
  gh secret set API_SECRET
  gh secret set FIREBASE_DB_URL
  gh secret set FIREBASE_SERVICE_ACCOUNT
  gh secret set SECRET_ENCRYPTION_KEY
  gh secret set BACKEND_URL

Azure Pipelines variable group (requires Azure DevOps CLI):
  az pipelines variable-group create --name cronjob-manager-prod --variables \
    API_SECRET=*** FIREBASE_DB_URL=*** FIREBASE_SERVICE_ACCOUNT=*** \
    SECRET_ENCRYPTION_KEY=*** BACKEND_URL=***

Recommended local preparation for JSON secrets:
  base64 -w0 service-account.json
HELP
