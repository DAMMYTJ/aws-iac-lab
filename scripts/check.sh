#!/usr/bin/env bash
# Runs the same checks as the CI pipeline. Needs: tofu, tflint, trivy, conftest.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n== %s ==\n' "$1"; }

step "1/6 Format"
tofu fmt -check -recursive

step "2/6 Validate (each module and each environment)"
work="$(mktemp -d)"
trap 'rm -rf "$work" plan-dev.json plan-prod.json' EXIT
for dir in modules/*/; do
  tofu -chdir="$dir" init -backend=false -input=false >/dev/null
  tofu -chdir="$dir" validate
done
# Environments are checked in a temporary copy without the S3 backend.
rsync -a --exclude '.terraform' --exclude '.git' --exclude '*.zip' --exclude 'docs' ./ "$work/"
for env in dev prod; do
  rm -f "$work/environments/$env/backend.tf"
  tofu -chdir="$work/environments/$env" init -backend=false -input=false >/dev/null
  tofu -chdir="$work/environments/$env" validate
done

step "3/6 TFLint"
tflint --init >/dev/null
tflint --recursive

step "4/6 Module tests"
for dir in modules/*/; do
  tofu -chdir="$dir" test
done

step "5/6 Trivy config scan"
trivy config --exit-code 1 --severity HIGH,CRITICAL .

step "6/6 Policy checks on both plans"
conftest verify --policy policy
for env in dev prod; do
  ./scripts/plan-json.sh "$env" "plan-$env.json"
  conftest test --policy policy "plan-$env.json"
done

printf '\nAll checks passed.\n'
