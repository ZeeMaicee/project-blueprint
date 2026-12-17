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
    E --> F[Gate 1 - design]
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
| Gate 1 — Design | Before coding | Architect + Security | `docs/00-index.md` |
| Gate 2 — Pre-deploy | Before deploy | Security + DevOps | `docs/12-deployment-plan.md` |
| Gate 3 — Post-deploy | Before done | DevOps + Security | Runbook + DRP |

## 4. Stop conditions

Stop and ask the user when:

- Requirements are ambiguous
- A gate fails
- A destructive action or production access is needed
- Scope or cost grows beyond the plan
- A third-party tool/skill must be installed
- Two agents conflict on the same files

## 5. Per-phase checklist

- [ ] Previous phase Done
- [ ] Phase file and acceptance criteria read
- [ ] Tasks assigned with handoff format
- [ ] Implementation complete
- [ ] Tests pass
- [ ] Security checks pass
- [ ] Evidence recorded
- [ ] Tracker and memory updated
- [ ] User informed
