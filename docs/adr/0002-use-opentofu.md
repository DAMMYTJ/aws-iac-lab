# ADR 0002: Use OpenTofu

Status: Accepted

## Context
I needed an infrastructure-as-code tool. Terraform and OpenTofu use the same language and the same providers.

## Decision
I use OpenTofu 1.13.9, with the AWS provider pinned to `~> 6.0` (locked at 6.75.0 in the lock files).

## Consequences
- It is open source, and I do not have to worry about the licence for a project I put in a public repo.
- The skills carry over. The code is the same HCL, so someone who knows Terraform can read it straight away.
- The built-in test command (`tofu test`) with `mock_provider` let me test modules without any cloud or LocalStack.
- Some tools and docs still say "Terraform" only. I had to check each one against OpenTofu.
