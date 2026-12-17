# Phase Planning

How to split a project into phases that an AI agent can execute sequentially without losing context or skipping verification.

Align every phase with `docs/agents/20-roadmap.md` and follow the agent loop in `docs/agents/15-workflow.md`.

## Rules

1. **One phase = one shippable slice.** A phase should be completable in roughly 1–3 working days and end in a state that can be tested.
2. **Vertical slices, not layers.** Prefer "login works end to end" over "all models" or "all UI".
3. **Maximum ~7 tasks per phase.** More than that means the phase is too big.
4. **Every phase has acceptance criteria and security checks.** No phase is "just code".
5. **Dependencies are explicit.** A phase starts only when its dependencies are Done.
6. **Order**: foundation → auth → core features → integrations → hardening → deployment → operations.
7. **User sign-off first.** Phase 01 cannot start until the user has verified the mandatory documents and recorded the sign-off in `docs/00-index.md` §2.3.

## Standard phase order

| Phase | Typical content |
|---|---|
| 01 | Repo setup, CI skeleton, environments, base config, AGENTS.md verified |
| 02 | Database schema and migrations (3NF/BCNF) |
| 03 | Authentication and authorization (MFA-ready, roles, sessions) |
| 04–N | Core features, one vertical slice per phase |
| N+1 | Integrations and background jobs |
| N+2 | Hardening: headers, rate limits, dependency audit, secret scan |
| N+3 | Observability: logs, metrics, alerts, audit trail |
| N+4 | Backup implementation and restore drill |
| N+5 | Deployment (Gate 2) and post-deploy verification (Gate 3) |

Adjust to the project, but never move hardening, backup, and observability to "later after launch".

## Phase file template

Create `docs/phases/phase-NN-<slug>.md`:

```markdown
# Phase NN — <Name>

| Field | Value |
|---|---|
| Status | Not started |
| Depends on | Phase NN |
| Goal | One sentence describing the shippable outcome |

## Scope

- In scope: ...
- Out of scope: ...

## Tasks

- [ ] T-01 ...
- [ ] T-02 ...

## Acceptance criteria

- [ ] AC-01 ...
- [ ] AC-02 ...

## Security checks

- [ ] SC-01 ...
- [ ] SC-02 ...

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | | |
| SC-01 | | |

## Notes

- Decisions, blockers, follow-ups.
```

## Tracker protocol

`docs/00-index.md` holds the phase tracker. Update it:

- **Before starting**: set Status to `In progress` and record the start date. For Phase 01, first confirm the user verification sign-off in `docs/00-index.md` §2.3 is complete.
- **After finishing**: set Status to `Done`, record the completion date, and link the evidence.
- **On block**: set Status to `Blocked` and write the blocker in the phase file.
- Never mark a phase `Done` without passing its acceptance criteria and security checks.

## Definition of Done (per phase)

- [ ] All tasks complete
- [ ] Acceptance criteria pass
- [ ] Security checks pass
- [ ] Tests run and pass
- [ ] Documentation updated (docs that the phase affects)
- [ ] Tracker updated with evidence
- [ ] User informed and asked to proceed

## Scope changes

If scope changes mid-phase:

1. Stop.
2. Write the change in the phase file under "Notes".
3. Decide: defer to a later phase or expand the current one.
4. Update the tracker and, if needed, the PRD/SRS.
5. Get user confirmation before continuing.
