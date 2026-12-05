# Notes: aws-iac-lab

These are my notes on what I built in this repo, what went wrong along the way, and what is still missing. Everything runs against LocalStack on my MacBook, not real AWS.

## Phase 1: LocalStack, state and the first bucket

LocalStack runs in Docker from `compose.yaml`, pinned by digest (2026.11.2). Since 2026.03 it needs an auth token, so I made a free Hobby account. `scripts/up.sh` reads the token from `~/.localstack-token`, starts the container, waits until it answers, and creates the state bucket (`lab-tfstate`) with versioning on.

OpenTofu keeps its state in that bucket with `use_lockfile = true`. The first resource was a private, versioned bucket. I ran `tofu plan` a second time and it said `No changes`, which is how I knew it was repeatable.

## Phase 2: network module

`modules/network` makes a VPC, two public and two private subnets across two zones, an internet gateway, route tables, and two security groups. The web group takes ports 80 and 443 from the internet and can only talk to the app group. The app group only accepts port 8080 from the web group. The default security group is closed. There is no NAT gateway on purpose, so the private subnets cannot reach the internet.

LocalStack returns the referenced security group with the account id in front and does not keep rule descriptions, so the plan showed two changes that were not real. I added `ignore_changes` for those two attributes on those two rules, with a comment. The downside is a real change to those two attributes would not show up.

## Phase 3: secure bucket module

`modules/secure-bucket` makes a KMS key (rotation on) and alias, a bucket with all four public access blocks, versioning, KMS encryption and a policy that refuses non-HTTPS requests, plus a role that can only list and read that bucket and decrypt with that key.

I moved my first bucket into this module with `moved` blocks, so OpenTofu renamed it in the state instead of destroying and recreating it. The plan showed 3 moves and 0 to destroy. (Later I rebuilt everything from scratch for Phase 6 and dropped the blocks.)

## Phase 4: queue, function and table

`modules/event-pipeline` makes an SQS queue with a dead-letter queue, a DynamoDB table (on demand, with point-in-time recovery), and a Python Lambda function. The function reads batches from the queue and saves each message as a row. Its role can only read that queue, write that table and write its own logs.

For the function to run, LocalStack has to start containers, so `compose.yaml` mounts the Docker socket. With Colima the path `/var/run/docker.sock` is inside the Colima VM, which is what the container mount needs.

`scripts/smoke-test.sh` sends a message and waits until it is in the table. It took about 4 to 6 seconds each time.

## Phase 5: checks and CI

`scripts/check.sh` runs six steps: format, validate, TFLint, module tests, Trivy and policy checks. The same steps run in GitHub Actions.

Things that went wrong on the way:

- My first test used `length()` on a single resource, which counts attributes, not resources. I rewrote it to check which route table the internet route is on.
- The pretend provider gives every resource the same made-up id, so my "different route table" check could never fail. I set two different ids inside that test.
- The pretend provider also invents ARNs, and the Lambda resource checks that its role is a real-looking ARN. I gave the mock real-looking ARNs for the role, queue, table and log group.
- The policy step first failed because the plan still tried to use the S3 backend. In the temporary copy I now remove `backend.tf`.

Trivy found nothing at HIGH or CRITICAL on the root and the three modules.

## Phase 6: dev and prod

The root files moved into `environments/dev`, and `environments/prod` was made from them. Both use the same three modules. Each has 37 resources and its own state key. Both pass the smoke test, and both plans say `No changes`.

Things that went wrong:

- I tried to move state by hand-waving and ended up with a mix of old and new resources. LocalStack still held the old role and table, so applying failed with "already exists". The fix was a full wipe.
- `docker compose down` refused to run, because `compose.yaml` insists on the token variable even to stop the container. So the old LocalStack never stopped. I added `scripts/down.sh` for this.
- After the prod apply, the state lock stayed behind. The plan then said `No changes`, so the state was complete, and I released the lock with `tofu force-unlock`. I do not know exactly why it stayed.

## Evidence

Screenshots are in `docs/evidence/`, one folder per phase.

## Known limits

- It runs on LocalStack, not real AWS. Differences exist, and I worked around one of them with `ignore_changes`.
- LocalStack keeps everything in memory. After a restart I run `up.sh` and `tofu apply` again.
- The Hobby account is for non-commercial use. The token lives in a file outside the repo.
- CI does not apply anything and does not start LocalStack. The only end-to-end test is the smoke test I run by hand.
- Locking is on, but I have not tested two runs at once.
- dev and prod share one LocalStack and one state bucket, so they are separate states but not separate accounts.
- The policy rules read the plan, which cannot show values known only after apply. IAM policy documents are checked by Trivy instead.
- The bucket rule matches a bucket to its encryption, versioning and access block by module, not by name. If a module made two buckets, one could hide a gap in the other.
- The state bucket is created by a script, so it is not covered by the checks.
- There is no NAT gateway, so the private subnets cannot reach the internet.
- The Lambda function only works because LocalStack can reach Docker. That is a limit of the local setup.

## Not done yet

- A real AWS deployment.
- Applying from CI.
- Testing two runs against the same state at once.
