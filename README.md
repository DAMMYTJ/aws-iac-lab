# aws-iac-lab

AWS infrastructure written as code with OpenTofu and built against a local AWS emulator (LocalStack). It has a network, an encrypted bucket, and a queue-function-table pipeline, built once as modules and used for both a `dev` and a `prod` environment. Every push runs formatting, validation, linting, tests, a security scan and policy checks in GitHub Actions.

This was not deployed on real AWS. LocalStack answers the same API calls, so the code is real, but the account and the bill are not. The limits of that are listed below.

## What it demonstrates

- **Reusable modules:** `network`, `secure-bucket` and `event-pipeline`. `dev` and `prod` both use them and only differ in names, address ranges and a few settings.
- **Remote state with locking:** state lives in an S3 bucket (in LocalStack) with a lock file, one state per environment.
- **Secure by default:** the bucket is encrypted with a KMS key that rotates, blocks all public access, is versioned, and refuses non-HTTPS requests. The private subnets have no route to the internet.
- **Least privilege:** the reader role can only list and read one bucket and decrypt with one key. The function can only read its queue, write its table and write its own logs.
- **Tests that need no cloud:** 11 `tofu test` checks against a pretend AWS.
- **Checks before anything is applied:** `tofu fmt`, `validate`, TFLint, a Trivy config scan, and Conftest (OPA/Rego) rules that read the plan as JSON.
- **Everything pinned:** every GitHub Action is pinned to a commit SHA, the Conftest and LocalStack images are pinned by digest, and the provider versions are in lock files.
- **A real end-to-end test:** `scripts/smoke-test.sh` sends a message to the queue and waits until the function has saved it in the table.

## How it fits together

![Architecture: my Mac runs OpenTofu against LocalStack, which holds the state bucket and the dev and prod environments, both built from the same three modules. GitHub Actions runs six checks on every push.](docs/architecture.svg)

The pipeline module: a message goes into the queue, the function saves it in the table, and a message that fails 3 times (5 in prod) moves to a dead-letter queue.

## Try it yourself

You need Docker (I use Colima), OpenTofu, the AWS CLI, and a free LocalStack Hobby account. Put its token in `~/.localstack-token`. The scripts read it from there and it never goes into the repo.

```
./scripts/up.sh                       # start LocalStack and create the state bucket
cd environments/dev
tofu init
tofu apply
cd ../..
./scripts/smoke-test.sh dev           # send a message and check it reaches the table
./scripts/check.sh                    # run the same checks as CI
./scripts/down.sh                     # stop LocalStack and throw everything away
```

LocalStack keeps everything in memory, so after `down.sh` (or a restart) you start again with `up.sh` and `tofu apply`.

## The checks

| Step | Tool | What it checks |
|---|---|---|
| 1 | `tofu fmt -check` | Files are formatted |
| 2 | `tofu validate` | Every module and both environments are valid |
| 3 | TFLint (AWS ruleset) | Bad AWS settings and unused code |
| 4 | `tofu test` | 11 tests on the three modules, against a pretend AWS |
| 5 | Trivy config scan | HIGH and CRITICAL security problems in the Terraform |
| 6 | Conftest | Rules on the plan of each environment: encrypted, versioned and private buckets, only ports 80 and 443 open to the internet, key rotation on, DynamoDB backups on |

The rules have their own tests too (`conftest verify`). The CI workflow runs all six steps, and `scripts/check.sh` runs the same ones on my Mac.

## What is in the repo

| Path | What it is |
|---|---|
| `modules/` | The three modules, each with its own tests |
| `environments/dev`, `environments/prod` | The two environments, each with its own state |
| `policy/` | Rego rules for the plan, and tests for the rules |
| `scripts/` | Start and stop LocalStack, the smoke test, the local checks |
| `compose.yaml` | LocalStack, pinned by digest |
| `.github/workflows/ci.yml` | The CI pipeline |
| `docs/adr/` | Why I made the main decisions |
| `docs/evidence/` | Screenshots from each phase |
| `NOTES.md` | What I built phase by phase, what went wrong, and the known limits |

## Known limits

The full list is in [NOTES.md](NOTES.md). The main ones:

- It runs on LocalStack, not real AWS. Some behaviour differs, and I had to work around one difference (see NOTES).
- LocalStack keeps everything in memory, so nothing survives a restart.
- CI does not apply anything. It checks and plans only. Applying is something I do on my Mac.
- The policy rules read the plan, and the plan does not show values that are only known after apply. The IAM policies are covered by the Trivy scan instead.
- The LocalStack Hobby account is for non-commercial use.
- No NAT gateway, so the private subnets cannot reach the internet. That was on purpose.

## Decisions

- [0001 Use LocalStack, not a real AWS account](docs/adr/0001-use-localstack-not-a-real-aws-account.md)
- [0002 Use OpenTofu](docs/adr/0002-use-opentofu.md)
- [0003 State in S3 with a lock file, one state per environment](docs/adr/0003-state-in-s3-with-lock-file-one-state-per-environment.md)
- [0004 dev and prod are folders that use the same modules](docs/adr/0004-dev-and-prod-are-folders-using-the-same-modules.md)
- [0005 CI needs no cloud and no secrets](docs/adr/0005-ci-needs-no-cloud-and-no-secrets.md)
