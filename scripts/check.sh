#!/usr/bin/env bash
# Runs the same checks as the CI pipeline. Needs: tofu, tflint, trivy, conftest.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n== %s ==\n' "$1"; }

step "1/6 Format"
tofu fmt -check -recursive

step "2/6 Validate (each module, then the root)"
for dir in modules/*/; do
  tofu -chdir="$dir" init -backend=false -input=false >/dev/null
  tofu -chdir="$dir" validate
done
work="$(mktemp -d)"
trap 'rm -rf "$work" plan.json' EXIT
rsync -a --exclude '.terraform' --exclude '.git' --exclude '*.zip' --exclude 'docs' ./ "$work/"
tofu -chdir="$work" init -backend=false -input=false >/dev/null
tofu -chdir="$work" validate

step "3/6 TFLint"
tflint --init >/dev/null
tflint --recursive

step "4/6 Module tests"
for dir in modules/*/; do
  tofu -chdir="$dir" test
done

step "5/6 Trivy config scan"
trivy config --exit-code 1 --severity HIGH,CRITICAL .

step "6/6 Policy checks on the plan"
conftest verify --policy policy
./scripts/plan-json.sh plan.json
conftest test --policy policy plan.json

printf '\nAll checks passed.\n'
