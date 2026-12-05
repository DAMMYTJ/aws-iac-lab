#!/usr/bin/env bash
# Start LocalStack and make sure the bucket that holds the OpenTofu state exists.
set -euo pipefail
cd "$(dirname "$0")/.."

TOKEN_FILE="${LOCALSTACK_TOKEN_FILE:-$HOME/.localstack-token}"
if [ ! -s "$TOKEN_FILE" ]; then
  echo "No LocalStack token found in $TOKEN_FILE" >&2
  exit 1
fi
LOCALSTACK_AUTH_TOKEN="$(cat "$TOKEN_FILE")"
export LOCALSTACK_AUTH_TOKEN

docker compose up -d

echo "Waiting for LocalStack to answer..."
ready=0
for _ in $(seq 1 60); do
  if curl -fs http://localhost:4566/_localstack/health >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 2
done
if [ "$ready" != 1 ]; then
  echo "LocalStack did not become ready. Last log lines:" >&2
  docker compose logs --tail 30 localstack >&2
  exit 1
fi

# LocalStack accepts any credentials, these are just placeholders.
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
AWS="aws --endpoint-url http://localhost:4566"

# The state bucket has to exist before OpenTofu can store state in it.
if ! $AWS s3api head-bucket --bucket lab-tfstate >/dev/null 2>&1; then
  $AWS s3api create-bucket --bucket lab-tfstate >/dev/null
fi
$AWS s3api put-bucket-versioning --bucket lab-tfstate \
  --versioning-configuration Status=Enabled

echo "LocalStack is ready and the state bucket lab-tfstate exists."
