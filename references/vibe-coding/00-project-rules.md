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
2. `docs/00-index.md` — brief, trackers, gates
3. `docs/01-brd.md` → `docs/14-drp.md` — project documentation
4. `docs/agents/` — roles, workflow, standards
5. `docs/phases/` — the active phase

If code and docs disagree, **stop and ask**. Do not silently pick one.

## 2. Execution rules

- One phase at a time. No parallel phase work.
- Read the active phase file and its acceptance criteria before coding.
- No scope creep. Record change requests in the phase file and ask the user.
- Update `docs/00-index.md` and `docs/agents/14-project-memory.md` after every phase.
- Evidence before "done": tests, logs, screenshots, links.
- Never delete documentation to "clean up".

## 3. Security rules (non-negotiable)

- Backup **3-2-1-1-0**: 3 copies, 2 media, 1 offsite, 1 immutable/offline, **0 restore errors**.
- MFA for privileged accounts, cloud, repos, and backups.
- Production and backup access stay separate (credentials, roles, accounts).
- Service accounts are non-human, least privilege, rotatable; user accounts are separate.
- `.env` and secrets never enter git. Use a secret manager and `.env.example`.
- Database at 3NF/BCNF; document any denormalization.
- No deploy without Gate 2; no "done" without Gate 3.
- Reduce attack surface, harden access, visibility & recovery — every release.

## 4. Code rules

- Follow `17-coding-standard.md` and `18-testing-standard.md`.
- Every change has tests; never disable a failing test to pass.
- No debug code, commented-out blocks, or secrets in logs.
- Parameterized queries only. Validate input server-side.
- Keep commits small and focused; use the commit convention.

## 5. Communication rules

- Use the handoff format in `13-agent-communication.md`.
- Report blockers early; never silently change scope.
- Ask when ambiguous; never invent requirements.
- Write decisions and lessons to `14-project-memory.md`.

## 6. Definition of Done

- [ ] Acceptance criteria pass
- [ ] Tests pass and new tests added
- [ ] Security checks for the phase pass
- [ ] Docs and trackers updated
- [ ] Evidence recorded
- [ ] Reporter summary delivered
- [ ] User informed and asked to proceed

## 7. Stop and escalate when

- A destructive or irreversible action is required
- Production access or credentials are needed
- A requirement is ambiguous or missing
- A gate fails
- A third-party tool or skill must be installed
- Cost, time, or scope exceeds the agreed plan
