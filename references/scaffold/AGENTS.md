# AGENTS.md — {{PROJECT_NAME}}

Instructions for AI coding agents working on this repository. Read this first.

## Project overview

[Fill: one paragraph — what this project is, who it serves, and its current state.]

## Source of truth

All planning and design documents live in `docs/`. Read them in order before coding:

1. `docs/00-index.md` — brief, trackers, gates
2. `docs/01-brd.md` → `docs/14-drp.md` — full documentation suite
3. `docs/phases/` — the active phase and its acceptance criteria

If code and docs disagree, stop and ask the user which one is correct. Do not silently pick one.

## Workflow rules

- Execute **one phase at a time**, in order. Start only when the previous phase is Done.
- Before coding: read the active phase file and its acceptance criteria.
- After coding: run tests, record evidence, update the phase file and `docs/00-index.md`.
- Do not mark work done without passing acceptance criteria and security checks.
- Ask before expanding scope.

## Security rules (non-negotiable)

- Never commit `.env` or secrets. Use `.env.example` and a secret manager.
- MFA for privileged accounts; service and user accounts stay separate.
- Least privilege for every role and service account.
- No deploy without Gate 2 in `docs/12-deployment-plan.md` / `references/security-gates.md`.
- Backups follow 3-2-1-1-0; restore drills must pass with 0 errors.
- Keep the database at 3NF/BCNF; document any denormalization.
- Log security-relevant events; never log secrets or PII.

## Commands

| Task | Command |
|---|---|
| Install | [Fill] |
| Dev server | [Fill] |
| Test | [Fill] |
| Lint / typecheck | [Fill] |
| Build | [Fill] |
| Deploy | [Fill] |

## Conventions

- Language / stack: [Fill]
- Code style and formatter: [Fill]
- Commit messages: [Fill]
- Branch strategy: [Fill]
- PR rules: [Fill]

## Do not

- Do not edit `docs/00-index.md` history rows; append new ones.
- Do not delete documentation to "clean up".
- Do not run destructive database commands without a verified backup.
