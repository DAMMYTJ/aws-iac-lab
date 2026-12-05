#!/usr/bin/env bash
# Stops LocalStack and throws away everything in it (it keeps its data in memory).
# Run ./scripts/up.sh afterwards to start it again from empty.
set -euo pipefail
cd "$(dirname "$0")/.."

# docker compose wants the token variable to exist even when it only stops the container.
LOCALSTACK_AUTH_TOKEN=unused docker compose down
echo "LocalStack is stopped and empty."
