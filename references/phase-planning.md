# Phase Planning

How to split a project into phases that an AI agent can execute sequentially without losing context, skipping verification, or drifting from the documents.

Align every phase with `docs/agents/20-roadmap.md` and follow the agent loop in `docs/agents/15-workflow.md`.

## Rules

1. **One phase = one shippable slice.** A phase should be completable in roughly 1–3 working days and end in a state that can be tested.
2. **Vertical slices, not layers.** Prefer "login works end to end" over "all models" or "all UI".
3. **Maximum ~7 tasks per phase.** More than that means the phase is too big.
4. **Every phase has acceptance criteria and security checks.** No phase is "just code".
5. **Dependencies are explicit.** A phase starts only when its dependencies are Done.
6. **Order**: foundation → auth → core features → integrations → hardening → deployment → operations.
7. **User sign-off first.** Phase 01 cannot start until the user has verified the mandatory documents and recorded the sign-off in `docs/00-index.md` §2.3.
8. **Every task is traceable and executable.** A task names its requirement (or acceptance criterion / security check) and the exact file path(s) it touches.
9. **Tests first.** The first task of each story slice writes failing tests; implementation follows. Tests are never optional unless the user explicitly waives them in `docs/00-index.md` §2.4.
10. **MVP first.** P1/MVP story slices come before P2/P3. Demo the slice, then extend.
11. **Converge before Done.** Before a phase is marked Done, run the converge check in `references/converge.md`. Append remaining gaps as `CT-xx` tasks (append-only) and re-check until the verdict is `Converged` or the user explicitly accepts the remaining items in writing.

## Standard phase order

| Phase | Typical content |
|---|---|
| 01 | Repo setup, CI skeleton, environments, base config, AGENTS.md verified |
| 02 | Database schema and migrations (3NF/BCNF) |
| 03 | Authentication and authorization (MFA-ready, roles, sessions) |
| 04–N | Core features, one vertical slice per phase, P1/MVP first |
| N+1 | Integrations and background jobs |
| N+2 | Hardening: headers, rate limits, dependency audit, secret scan |
| N+3 | Observability: logs, metrics, alerts, audit trail |
| N+4 | Backup implementation and restore drill |
| N+5 | Deployment (Gate 2) and post-deploy verification (Gate 3) |

Adjust to the project, but never move hardening, backup, and observability to "later after launch".

## Task format

```markdown
- [ ] T-001 [P] [FR-03] [`src/auth/login.ts`, `tests/auth/login.test.ts`] Write failing login tests for valid, invalid, and locked accounts
```

| Part | Meaning |
|---|---|
| `T-001` | Sequential task ID inside the phase. Never renumbered or reused. `CT-xx` is reserved for convergence tasks appended by the converge check. |
| `[P]` | Optional. The task may run in parallel with other `[P]` tasks: different files, no dependency on unfinished tasks. Omit otherwise. |
| `[FR-03]` | Trace tag: at least one of `[BR-xx]`, `[FR-xx]`, `[NFR-xx]`, `[AC-xx]`, `[SC-xx]`. Every task traces back to a requirement, acceptance criterion, or security check. |
| `` `path/file` `` | Exact file path(s) the task touches. If the path is unknown, discover it in an earlier setup task instead of guessing. |
| Description | One observable outcome with the way to verify it (test command, check, or evidence). |

Task groups run in this order: **Setup → Foundational → story slices (P1/MVP first, then P2, P3) → Polish & security**.

- Each group ends with a `Checkpoint:` line naming the command or check that proves the group is done.
- Tests-first order inside each slice: write failing tests → implement → make tests pass → security review.
- If a phase needs more than ~7 tasks, split the phase — do not drop verification.
- Every acceptance criterion and security check maps to at least one task or evidence entry.

## Phase file template

Create `docs/phases/phase-NN-<slug>.md`:

```markdown
# Phase NN — <Name>

| Field | Value |
|---|---|
| Status | Not started |
| Depends on | Phase NN |
| Goal | One sentence describing the shippable outcome |
| Stories / requirements | US1 (P1), FR-01, FR-02 |

## Scope

- In scope: ...
- Out of scope: ...

## Tasks

### Setup

- [ ] T-001 [FR-xx] [`path/to/file`] ...
- [ ] T-002 [P] [FR-xx] [`path/to/other`] ...

Checkpoint: `<command>` passes.

### Foundational

- [ ] T-003 [FR-xx] [`path/to/file`] ...

Checkpoint: `<command>` passes.

### US1 — <story> (P1 — MVP)

- [ ] T-004 [FR-01] [`tests/feature.test.ts`] Write failing acceptance tests for ...
- [ ] T-005 [FR-01] [`src/feature.ts`] Implement ... until T-004 passes.

Checkpoint: `<test command>` passes; demo the slice.

### Polish & security

- [ ] T-00N [SC-01] [`path/to/file`] ...

Checkpoint: all security checks below pass.

## Acceptance criteria

- [ ] AC-01 ... (`FR-xx`)
- [ ] AC-02 ...

## Security checks

- [ ] SC-01 ... (map to the matching `security-gates.md` item when applicable)

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | | |
| SC-01 | | |
| Converge | Verdict: _pending_ | |

## Notes

- Decisions, blockers, follow-ups.

<!-- A "## Convergence" section is appended by references/converge.md only when gaps exist. -->
```

## Tracker protocol

`docs/00-index.md` holds the phase tracker. Update it:

- **Before starting**: set Status to `In progress` and record the start date. For Phase 01, first confirm the user verification sign-off in `docs/00-index.md` §2.3 is complete.
- **After finishing**: run the converge check (`references/converge.md`) first. Set Status to `Done` only when the verdict is `Converged` (or the user explicitly accepted the remaining items in writing), record the completion date, and link the evidence.
- **On block**: set Status to `Blocked` and write the blocker in the phase file.
- Never mark a phase `Done` without passing its acceptance criteria, security checks, and the converge check.

## Definition of Done (per phase)

- [ ] All tasks complete (including any appended `CT-xx` convergence tasks)
- [ ] Acceptance criteria pass
- [ ] Security checks pass
- [ ] Tests run and pass
- [ ] Converge verdict is `Converged`, or remaining items are explicitly accepted by the user in writing (owner + expiry, recorded in `docs/00-index.md` §2.4)
- [ ] Documentation updated (docs that the phase affects)
- [ ] Tracker updated with evidence
- [ ] User informed and asked to proceed

## Handoff to the next phase

Report in the standard handoff format (`docs/agents/13-agent-communication.md`) and include:

- Phase ID and verdict (`Converged`)
- Tasks completed and convergence tasks appended/closed
- Acceptance criteria and security checks with evidence links
- Files changed and decisions recorded
- Open risks, follow-ups, and the next phase's dependencies

## Scope changes

If scope changes mid-phase:

1. Stop.
2. Write the change in the phase file under "Notes".
3. Decide: defer to a later phase or expand the current one.
4. Update the tracker and, if needed, the PRD/SRS; record the change in `docs/agents/14-project-memory.md`.
5. Get user confirmation before continuing.
