# AGENTS.md — {{PROJECT_NAME}}

Instructions for AI coding agents working on this repository. Read this first.

## Project overview

[Fill: one paragraph — what this project is, who it serves, and its current state.]

## Source of truth

All planning and design documents live in `docs/`. Read them in order before coding:

1. `docs/00-index.md` — brief, trackers, gates
2. `docs/01-brd.md` → `docs/14-drp.md` — full documentation suite
3. `docs/agents/00-project-rules.md` — rules for every agent
4. `docs/agents/15-workflow.md` — the execution loop and gates
5. `docs/agents/20-roadmap.md` — milestones and phase mapping
6. `docs/phases/` — the active phase and its acceptance criteria

If code and docs disagree, stop and ask the user which one is correct. Do not silently pick one.

## Vibe coding pack

`docs/agents/` defines the agent roles (orchestrator, planner, architect, backend, frontend, QA, debug, security, DevOps, reporter), communication rules, project memory, workflow, repository structure, coding/testing standards, deployment index, and roadmap. Read `00-project-rules.md` first and follow the loop in `15-workflow.md`.

## User verification

Before coding starts, the user must read and verify the mandatory documents listed in `docs/00-index.md` §2.1: `docs/01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, and the core agent pack (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`). The user also reviews the reviewer-owned checklist `docs/checklists/requirements.md`.

- Do not start coding (Phase 4) until those documents are marked verified in the sign-off table, the checklist is reviewed, and the consistency check is clean (zero open CRITICAL/HIGH findings).
- Before UI phases, confirm `docs/09-uiux-spec.md`; before QA, confirm `docs/11-test-plan.md`; before deploy, confirm `docs/12-deployment-plan.md`.
- If the user requests changes, update the documents, re-run clarify and the consistency check, and re-confirm.
- Never assume approval; wait for the user's explicit confirmation.

## Document markers

- Replace every `[Fill: ...]` template placeholder while filling the documents.
- Never guess a critical requirement (auth, sensitive data, money, compliance, retention, backup/DR): write `[NEEDS CLARIFICATION: <question>]` and ask the user.
- Mark non-critical defaults as `[ASSUMPTION: <statement>]` so the user can confirm or change them.
- Waived items are rewritten as `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4.

## Workflow rules

- Execute **one phase at a time**, in order. Start only when the previous phase is Done.
- Before coding: read the active phase file and its acceptance criteria. Tasks use the traceable format `T-001 [P] [FR-xx] [path] ...`; tests first; P1/MVP slices first.
- After coding: run tests, record evidence, update the phase file and `docs/00-index.md`.
- Before marking a phase Done, run the converge check: append remaining gaps as `CT-xx` tasks (append-only) until the verdict is `Converged` or the user accepts the remaining items in writing.
- Do not mark work done without passing acceptance criteria, security checks, and the converge check.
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
