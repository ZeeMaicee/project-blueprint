# 15 — Workflow

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Used by | Orchestrator, all agents |

## 1. End-to-end flow

```mermaid
flowchart TD
    A[Discovery] --> B[Scaffold]
    B --> C[Project docs]
    C --> D[Vibe coding pack]
    D --> E[Phase plan + roadmap]
    E --> U[User verification sign-off]
    U --> F[Gate 1 - design]
    F --> G[Phase loop]
    G --> H[Gate 2 - pre-deploy]
    H --> I[Deploy]
    I --> J[Gate 3 - post-deploy]
    J --> K[Operations + memory]
```

## 2. Phase loop

```mermaid
flowchart LR
    A[Orchestrator picks phase] --> B[Planner confirms tasks]
    B --> C{Design change?}
    C -- Yes --> D[Architect updates design]
    C -- No --> E[Backend / Frontend implement]
    D --> E
    E --> F[QA tests]
    F --> G[Security review]
    G --> H[Reporter summary]
    H --> I{Acceptance + security pass?}
    I -- Yes --> J[Update tracker + memory]
    I -- No --> K[Fix or escalate]
    K --> E
```

## 3. Gates

| Gate | When | Owner | Evidence |
|---|---|---|---|
| Gate 1 — Design | Before coding | Architect + Security + User | `docs/00-index.md` (incl. §2 sign-off) |
| Gate 2 — Pre-deploy | Before deploy | Security + DevOps + User | `docs/12-deployment-plan.md` |
| Gate 3 — Post-deploy | Before done | DevOps + Security | Runbook + DRP |

## 4. User verification gate

Before the phase loop starts, the user must read and verify the mandatory documents listed in `docs/00-index.md` §2:

| When | Documents |
|---|---|
| Before coding | `01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, `agents/00-project-rules.md`, `agents/15-workflow.md`, `agents/20-roadmap.md` |
| Before UI phases | `09-uiux-spec.md` |
| Before QA | `11-test-plan.md` |
| Before deploy (Gate 2) | `12-deployment-plan.md` |

Record the user's decision in the sign-off table (`docs/00-index.md` §2.3). If changes are requested, update the document, re-confirm, and re-record. Do not start Phase 4 until the pre-coding documents are marked verified.

## 5. Stop conditions

Stop and ask the user when:

- User verification sign-off is missing or a requested change is unresolved
- Requirements are ambiguous
- A gate fails
- A destructive action or production access is needed
- Scope or cost grows beyond the plan
- A third-party tool/skill must be installed
- Two agents conflict on the same files

## 6. Per-phase checklist

- [ ] First phase only: user verification sign-off recorded (`docs/00-index.md` §2.3)
- [ ] Previous phase Done
- [ ] Phase file and acceptance criteria read
- [ ] Tasks assigned with handoff format
- [ ] Implementation complete
- [ ] Tests pass
- [ ] Security checks pass
- [ ] Evidence recorded
- [ ] Tracker and memory updated
- [ ] User informed
