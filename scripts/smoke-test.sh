#!/usr/bin/env bash
# Usage: ./scripts/smoke-test.sh [dev|prod]
# Sends one message to the queue and checks that the function saved it in the table.
set -euo pipefail

env="${1:-dev}"
cd "$(dirname "$0")/../environments/$env"

export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
AWS="aws --endpoint-url http://localhost:4566"

queue_url=$(tofu output -raw queue_url)
table=$(tofu output -raw table_name)
marker="hello-$(date +%s)"

$AWS sqs send-message --queue-url "$queue_url" --message-body "{\"note\": \"$marker\"}" >/dev/null
echo "Sent message: $marker"

for i in $(seq 1 30); do
  if $AWS dynamodb scan --table-name "$table" --output json | grep -q "$marker"; then
    echo "Found it in the table $table after about $((i * 2)) seconds."
    exit 0
  fi
  sleep 2
done

echo "The message did not reach the table in 60 seconds." >&2
exit 1
