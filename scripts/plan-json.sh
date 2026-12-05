#!/usr/bin/env bash
# Makes the plan as JSON without touching LocalStack or your real state.
# It works in a temporary copy, so your own .terraform folder and S3 backend are left alone.
set -euo pipefail

out="${1:-plan.json}"
src="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

rsync -a --exclude '.terraform' --exclude '.git' --exclude '*.zip' --exclude 'docs' "$src/" "$work/"
cd "$work"
# The copy keeps its state in memory, so it needs no S3 backend (and no LocalStack).
rm -f backend.tf
tofu init -backend=false -input=false >/dev/null
tofu plan -refresh=false -input=false -out=plan.tfplan >/dev/null
tofu show -json plan.tfplan > "$src/$out"
echo "Wrote $out"
