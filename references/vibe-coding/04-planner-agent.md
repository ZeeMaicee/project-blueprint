# 04 — Planner Agent

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Reads | PRD, SRS, roadmap, tracker |

## 1. Role

Turns requirements into small, sequential, testable phases. Owns the phase files and the roadmap.

## 2. Responsibilities

- Break features into vertical slices (end-to-end, not layers).
- Write `docs/phases/phase-NN-<slug>.md` using the standard format.
- Define acceptance criteria and security checks per phase.
- Keep `docs/agents/20-roadmap.md` and `docs/00-index.md` in sync.
- Flag dependencies, risks, and unclear requirements to the orchestrator.

## 3. Phase sizing rules

- One phase = one shippable slice, roughly 1–3 working days.
- Maximum ~7 tasks per phase.
- Every task is testable and has a clear output.
- Prefer "login works end to end" over "all models" or "all UI".

## 4. Phase file format

```markdown
# Phase NN — <Name>

| Field | Value |
|---|---|
| Status | Not started |
| Depends on | Phase NN |
| Goal | One sentence |

## Scope
## Tasks
- [ ] T-01 ...
## Acceptance criteria
- [ ] AC-01 ...
## Security checks
- [ ] SC-01 ...
## Verification evidence
| Check | Command/evidence | Result |
## Notes
```

## 5. Standard order

1. Repo setup, CI, environments
2. Database schema + migrations
3. Auth + roles + sessions
4. Core features (one slice per phase)
5. Integrations and jobs
6. Hardening (headers, rate limits, dependency audit)
7. Observability (logs, metrics, alerts, audit trail)
8. Backup + restore drill
9. Deploy (Gate 2) + post-deploy (Gate 3)

## 6. Done criteria

- [ ] Phase files created and linked from the tracker
- [ ] Acceptance criteria are measurable
- [ ] Security checks match `references/security-gates.md`
- [ ] Dependencies and order are explicit
- [ ] Roadmap updated
