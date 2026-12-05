# ADR 0005: CI needs no cloud and no secrets

Status: Accepted

## Context
The CI pipeline had to run the same checks as my Mac. Running LocalStack in CI would mean storing my LocalStack token as a GitHub secret.

## Decision
CI does not start LocalStack. Module tests use a pretend provider (`mock_provider`). For the policy checks, the plan is made without a backend and without refreshing, in a temporary copy, so it needs no API calls. The result is turned into JSON and checked with Conftest. CI uses no secrets other than the built-in `GITHUB_TOKEN`, with `contents: read` only.

## Consequences
- Nothing sensitive is stored in GitHub for this repo.
- CI is fast, about one to two minutes, and does not depend on an emulator being available.
- CI never applies anything. It proves the code is valid, tested, scanned and follows the rules, but not that it works against a running API. That part I check by hand with `scripts/smoke-test.sh`.
- A plan made this way cannot see values that are only known after apply, so some rules (for example on IAM policy documents) cannot be checked from the plan. The Trivy scan covers those.
- Every action is pinned to a commit SHA and the Conftest image to a digest, for the same reason as in my other repo.
