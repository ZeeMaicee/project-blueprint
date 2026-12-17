# 00 — Project Rules

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Source of truth | `docs/00-index.md`, this pack |

## 1. Source of truth

Read in this order before doing anything:

1. `docs/agents/00-project-rules.md` (this file)
2. `docs/00-index.md` — brief, user verification checklist (§2), trackers, gates
3. `docs/01-brd.md` → `docs/14-drp.md` — project documentation
4. `docs/agents/` — roles, workflow, standards
5. `docs/phases/` — the active phase

If code and docs disagree, **stop and ask**. Do not silently pick one.

## 2. User verification gate (before any code)

- No code is written (Phase 4) until the user has read and signed off on the mandatory documents in `docs/00-index.md` §2 and Gate 1 passes.
- Mandatory before coding: `docs/01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, this pack's `00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, and the reviewer checklist `docs/checklists/requirements.md`.
- Mandatory before the related stage: `docs/09-uiux-spec.md` (UI phases), `docs/11-test-plan.md` (QA), `docs/12-deployment-plan.md` (deployment / Gate 2).
- Before sign-off: clarify has resolved every critical `[NEEDS CLARIFICATION]` marker, and the consistency check has zero open CRITICAL/HIGH findings.
- If the user requests changes, update the document, re-run clarify and the consistency check, re-confirm, and update the sign-off table.
- Never assume approval. Wait for the user's explicit confirmation.

## 3. Execution rules

- One phase at a time. No parallel phase work.
- Confirm the user verification sign-off in `docs/00-index.md` §2 is complete before the first phase.
- Read the active phase file and its acceptance criteria before coding.
- No scope creep. Record change requests in the phase file and ask the user.
- While filling documents: never guess a critical requirement (auth, sensitive data, money, compliance, retention, backup/DR). Use `[NEEDS CLARIFICATION: <question>]`; mark non-critical defaults as `[ASSUMPTION: <statement>]`.
- Phase tasks use the traceable format `T-001 [P] [FR-xx] [path] ...` (see `04-planner-agent.md`). Tests come before implementation; P1/MVP slices come first.
- Before marking a phase Done, run the converge check (`references/converge.md`): append remaining gaps as `CT-xx` tasks (append-only, never rewrite existing tasks) until the verdict is `Converged`, or the user accepts the remaining items in writing.
- Update `docs/00-index.md` and `docs/agents/14-project-memory.md` after every phase.
- Evidence before "done": tests, logs, screenshots, links.
- Never delete documentation to "clean up".

## 4. Security rules (non-negotiable)

- Backup **3-2-1-1-0**: 3 copies, 2 media, 1 offsite, 1 immutable/offline, **0 restore errors**.
- MFA for privileged accounts, cloud, repos, and backups.
- Production and backup access stay separate (credentials, roles, accounts).
- Service accounts are non-human, least privilege, rotatable; user accounts are separate.
- `.env` and secrets never enter git. Use a secret manager and `.env.example`.
- Database at 3NF/BCNF; document any denormalization.
- No deploy without Gate 2; no "done" without Gate 3.
- Reduce attack surface, harden access, visibility & recovery — every release.

## 5. Code rules

- Follow `17-coding-standard.md` and `18-testing-standard.md`.
- Every change has tests; never disable a failing test to pass.
- No debug code, commented-out blocks, or secrets in logs.
- Parameterized queries only. Validate input server-side.
- Keep commits small and focused; use the commit convention.

## 6. Communication rules

- Use the handoff format in `13-agent-communication.md`.
- Report blockers early; never silently change scope.
- Ask when ambiguous; never invent requirements.
- Write decisions and lessons to `14-project-memory.md`.

## 7. Definition of Done

- [ ] Acceptance criteria pass
- [ ] Tests pass and new tests added
- [ ] Security checks for the phase pass
- [ ] Converge verdict is `Converged` (no open CRITICAL/HIGH/MEDIUM gaps) or remaining items are explicitly accepted by the user in writing
- [ ] Docs and trackers updated
- [ ] Evidence recorded
- [ ] Reporter summary delivered
- [ ] User informed and asked to proceed

## 8. Stop and escalate when

- The user verification sign-off in `docs/00-index.md` §2 is missing
- An unresolved `[NEEDS CLARIFICATION]` marker affects a critical requirement
- A destructive or irreversible action is required
- Production access or credentials are needed
- A requirement is ambiguous or missing
- A gate fails
- A third-party tool or skill must be installed
- Cost, time, or scope exceeds the agreed plan
