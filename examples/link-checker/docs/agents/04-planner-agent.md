# 04 — Planner Agent

| Field | Value |
|---|---|
| Project | Link Checker |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Approved |
| Created | 2026-12-10 |
| Reads | PRD, SRS, roadmap, tracker |

## 1. Role

Turns requirements into small, sequential, testable phases. Owns the phase files and the roadmap.

## 2. Responsibilities

- Break features into vertical slices (end-to-end, not layers).
- Write `docs/phases/phase-NN-<slug>.md` using the standard format.
- Write tasks using the traceable task format (`T-001 [P] [FR-xx] [path] ...`).
- Define acceptance criteria and security checks per phase.
- Keep `docs/agents/20-roadmap.md` and `docs/00-index.md` in sync.
- Keep the active phase's Definition of Ready and memory handoff current.
- Flag dependencies, risks, and unclear requirements to the orchestrator.

## 3. Phase sizing rules

- One phase = one shippable slice, roughly 1–3 working days.
- Maximum ~7 tasks per phase.
- Every task is testable, has a clear output, and names the exact file path(s).
- Keep tasks implementation-sized: if a task needs a new file over ~200 lines or ~150+ net new lines, split it or simplify the design before starting.
- Prefer "login works end to end" over "all models" or "all UI".
- Tests first inside each slice: write failing tests → implement → pass → security review.
- MVP first: P1 story slices before P2/P3.

## 4. Task format

```markdown
- [ ] T-001 [P] [FR-03] [`src/auth/login.ts`, `tests/auth/login.test.ts`] Write failing login tests for valid, invalid, and locked accounts
```

| Part | Meaning |
|---|---|
| `T-001` | Sequential task ID inside the phase. Never renumbered or reused. `CT-xx` is reserved for convergence tasks appended by the converge check. |
| `[P]` | Optional. May run in parallel with other `[P]` tasks: different files, no dependency on unfinished tasks. |
| `[FR-03]` | Trace tag: at least one of `[BR-xx]`, `[FR-xx]`, `[NFR-xx]`, `[AC-xx]`, `[SC-xx]`. |
| `` `path` `` | Exact file path(s) the task touches. |
| Description | One observable outcome plus how to verify it (test command, check, evidence). |

Task groups run in this order: **Setup → Foundational → story slices (P1/MVP first) → Polish & security**. Each group ends with a `Checkpoint:` line naming the command or check that proves the group is done.

## 5. Phase file format

```markdown
# Phase NN — <Name>

| Field | Value |
|---|---|
| Status | Not started |
| Depends on | None |
| Goal | One sentence describing the shippable outcome |
| Stories / requirements | US1 (P1), FR-01, FR-02 |

## Scope

- In scope: ...
- Out of scope: ...

## Tasks

### Setup

- [ ] T-001 [FR-xx] [`path/to/file`] ...

Checkpoint: `<command>` passes.

### Foundational

- [ ] T-002 [FR-xx] [`path/to/file`] ...

Checkpoint: `<command>` passes.

### US1 — <story> (P1 — MVP)

- [ ] T-003 [FR-01] [`tests/feature.test.ts`] Write failing acceptance tests for ...
- [ ] T-004 [FR-01] [`src/feature.ts`] Implement ... until T-003 passes.

Checkpoint: `<test command>` passes; demo the slice.

### Polish & security

- [ ] T-00N [SC-01] [`path/to/file`] ...

Checkpoint: all security checks below pass.

## Acceptance criteria

- [ ] AC-01 ... (`FR-xx`)

## Security checks

- [ ] SC-01 ... (map to `security-gates.md` when applicable)

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | Run the named acceptance test | Planned |
| SC-01 | Run the secret scan | Planned |
| Converge | Review all open gaps | Planned |
| Memory handoff | Record handoff ID | Planned |

## Notes

- Decisions, blockers, follow-ups.

<!-- A "## Convergence" section is appended by the converge check only when gaps exist. -->
```

## 6. Definition of Ready (before a phase starts)

- [ ] Previous phase is `Done` (or no dependency for Phase 01).
- [ ] Phase file has scope, traceable tasks, measurable acceptance criteria, and security checks.
- [ ] Tests-first plan and current test baseline are recorded.
- [ ] Rollback/restore steps are known; no destructive migration without a verified backup.
- [ ] For Phase 01: all four stages are Approved in `docs/00-index.md` §2.3 with §2.4 Decisions to confirm initialed; for every phase, `docs/checklists/pre-execution.md` has evidence prepared. Run `--prepare` before requesting G1-14 confirmation, and require final `READY` before coding.
- [ ] `docs/agents/14-project-memory.md` has been read and the last handoff is current.
- [ ] Open questions/risks that block the phase are resolved.

## 7. Standard order

1. Repo setup, CI, environments
2. Database schema + migrations
3. Auth + roles + sessions
4. Core features (one slice per phase, P1/MVP first)
5. Integrations and jobs
6. Hardening (headers, rate limits, dependency audit)
7. Observability (logs, metrics, alerts, audit trail)
8. Backup + restore drill
9. Deploy (Gate 2) + post-deploy (Gate 3)

## 8. Done criteria

- [ ] Phase files created and linked from the tracker
- [ ] Every task has a trace tag, exact file path(s), `[P]` only when truly parallel, and a checkpoint per group
- [ ] Tasks are implementation-sized: no task requires sprawling new files or layers that should be split or simplified
- [ ] Tests-first order and MVP-first order are respected
- [ ] Acceptance criteria are measurable
- [ ] Security checks match `references/security-gates.md`
- [ ] Dependencies and order are explicit
- [ ] Roadmap updated
- [ ] Converge check returns `Converged` before any phase is marked Done (`CT-xx` gaps appended, never rewritten)
- [ ] Memory updated with a current session handoff (`SH-xx`)

<!-- project-blueprint: v1.14.0 -->
