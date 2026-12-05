# ADR 0004: dev and prod are folders that use the same modules

Status: Accepted

## Context
I wanted two environments without copying code. The options were workspaces, one folder with variable files, or one folder per environment.

## Decision
Each environment is its own folder (`environments/dev`, `environments/prod`) with a small amount of its own code: the provider, the backend, and a few lines that call the modules. All the real resources are in `modules/`. Prod differs only in names, address range (`10.1.0.0/16`), dead-letter retries (5 instead of 3) and log retention (30 days instead of 14).

## Consequences
- A change to a module reaches both environments, and the module tests cover both.
- Each environment has its own state and its own plan, and I can see exactly which folder I am in before I apply.
- The provider and backend settings are repeated in both folders. That is a small amount of duplication I accepted to keep them clearly separate.
- Both environments run in the same LocalStack, so their names carry the environment (`lab-dev-...`, `lab-prod-...`) to avoid clashes.
