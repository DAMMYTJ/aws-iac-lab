# ADR 0003: State in S3 with a lock file, one state per environment

Status: Accepted

## Context
State has to be shared and protected from two runs writing at once. I also did not want a mistake in dev to be able to damage prod's state.

## Decision
State is kept in an S3 bucket (in LocalStack) with `use_lockfile = true`, so no DynamoDB lock table is needed. Each environment has its own key: `aws-iac-lab/dev/terraform.tfstate` and `aws-iac-lab/prod/terraform.tfstate`. The state bucket itself is created by `scripts/up.sh`, not by OpenTofu, because the state has to exist before OpenTofu can use it.

## Consequences
- A broken dev state cannot touch prod's.
- Locking works, but I have not tested two runs at the same time. Once a lock stayed behind after an apply and I had to release it with `tofu force-unlock`. I only did that after checking nothing was running.
- Both states live in one bucket in one LocalStack, so they are separate files but not separate accounts. Real isolation would need separate accounts.
- The state bucket is created by a script, not by code, so that one step is not covered by the checks.
