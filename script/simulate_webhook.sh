#!/usr/bin/env bash
# Usage: ./script/simulate_webhook.sh <action> [pr_number] [pr_title]
#   action: opened | closed | merged | review_requested
#
# Requires: WEBHOOK_SECRET env var or reads from .env.development
#
# Example:
#   WEBHOOK_SECRET=abc123 ./script/simulate_webhook.sh opened 42 "Add login page"

set -euo pipefail

ACTION=${1:-opened}
PR_NUMBER=${2:-1}
PR_TITLE=${3:-"Test PR"}
BOARD_SLUG=${BOARD_SLUG:-my-project}
HOST=${HOST:-http://localhost:3000}
SECRET=${WEBHOOK_SECRET:-$(grep WEBHOOK_SECRET .env.development 2>/dev/null | cut -d= -f2 || echo "")}

if [ -z "$SECRET" ]; then
  echo "Error: Set WEBHOOK_SECRET env var to your board's webhook secret."
  exit 1
fi

MERGED="false"
STATE="open"
if [ "$ACTION" = "merged" ]; then
  MERGED="true"
  STATE="closed"
  ACTION="closed"
elif [ "$ACTION" = "closed" ]; then
  STATE="closed"
fi

DELIVERY_ID=$(uuidgen 2>/dev/null || cat /proc/sys/kernel/random/uuid)

PAYLOAD=$(cat <<JSON
{
  "action": "$ACTION",
  "pull_request": {
    "number": $PR_NUMBER,
    "title": "$PR_TITLE",
    "html_url": "https://github.com/acme/my-app/pull/$PR_NUMBER",
    "state": "$STATE",
    "merged": $MERGED,
    "user": { "login": "octocat" }
  }
}
JSON
)

SIG="sha256=$(echo -n "$PAYLOAD" | openssl dgst -sha256 -hmac "$SECRET" | awk '{print $2}')"

echo "Sending '$ACTION' event for PR #$PR_NUMBER to $HOST/webhooks/$BOARD_SLUG"
curl -s -o /dev/null -w "%{http_code}" \
  -X POST "$HOST/webhooks/$BOARD_SLUG" \
  -H "Content-Type: application/json" \
  -H "X-Hub-Signature-256: $SIG" \
  -H "X-GitHub-Event: pull_request" \
  -H "X-GitHub-Delivery: $DELIVERY_ID" \
  -d "$PAYLOAD"

echo " <- response code"
