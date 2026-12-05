# ADR 0001: Use LocalStack, not a real AWS account

Status: Accepted

## Context
I wanted to write and test real AWS infrastructure code without a bill and without the risk of leaving something running. I work on a MacBook with 16 GB of RAM, so I also could not run much locally.

## Decision
I run LocalStack (version 2026.11.2, pinned by digest) in Docker. The AWS provider is pointed at it with a custom endpoint for each service. I use a free Hobby account, which LocalStack now requires.

## Consequences
- No cost, and I can throw everything away and rebuild in a minute.
- The code is real OpenTofu and calls the real AWS API shapes, but nothing here was deployed on AWS. I describe it as "built against a local AWS emulator".
- LocalStack is not AWS. For example it returns security group references with the account id in front and does not keep rule descriptions, which made the plan show changes that were not real. I had to tell OpenTofu to ignore those two attributes on two rules.
- The Hobby account is for non-commercial use, and the token must stay out of the repo. It is read from a file in my home folder.
- LocalStack keeps data in memory, so everything is gone after a restart.
