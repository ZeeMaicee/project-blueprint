# Vibe Coding Pack — Agent Index

This folder contains the agent orchestration documents for {{PROJECT_NAME}}. They keep vibe coding directed: every agent knows its role, the workflow, and the evidence required.

## Reading order

0. `docs/00-index.md` §2 — the user verification checklist the user must sign off on before coding
1. `00-project-rules.md` — non-negotiable rules for all agents (includes the user verification gate)
2. `15-workflow.md` — the end-to-end loop and gates
3. `01-system-overview.md` — product and stack summary
4. `20-roadmap.md` — milestones and phase mapping
5. The role docs you need (`03`–`12`)
6. Standards: `16`, `17`, `18`
7. Memory: `14-project-memory.md`

## Document map

| File | Purpose | Canonical source |
|---|---|---|
| 00-project-rules.md | Rules for all agents | this pack |
| 01-system-overview.md | Product/stack summary | BRD/PRD/SRS/SAD |
| 02-architecture.md | Agent index for architecture | `docs/04-sad.md`, `docs/05-hld.md` |
| 03-orchestrator.md | Coordination and gates | this pack |
| 04-planner-agent.md | Phases and tasks | this pack |
| 05-architect-agent.md | Design ownership | SAD/HLD/LLD/DDD |
| 06-backend-agent.md | Backend implementation | SRS/API/DDD/TDD |
| 07-frontend-agent.md | Frontend implementation | UI/UX spec/API |
| 08-qa-agent.md | Testing and verification | Test plan |
| 09-debug-agent.md | Diagnosis and fixes | this pack |
| 10-security-agent.md | Security review and gates | Security baseline |
| 11-devops-agent.md | CI/CD, deploy, ops | Deployment plan/runbook/DRP |
| 12-reporter-agent.md | Status reports | this pack |
| 13-agent-communication.md | Handoff format | this pack |
| 14-project-memory.md | Decisions and lessons | this pack |
| 15-workflow.md | End-to-end workflow | this pack |
| 16-repository-structure.md | Repo layout | LLD |
| 17-coding-standard.md | Code conventions | LLD |
| 18-testing-standard.md | Test conventions | Test plan |
| 19-deployment.md | Agent index for deployment | `docs/12-deployment-plan.md` |
| 20-roadmap.md | Milestones and phases | tracker/phases |

## Status tracker

| # | Document | Status | Owner | Updated |
|---|---|---|---|---|
| 00 | Project rules | Draft | Orchestrator | {{DATE}} |
| 01 | System overview | Draft | Architect | {{DATE}} |
| 02 | Architecture index | Draft | Architect | {{DATE}} |
| 03 | Orchestrator | Draft | Orchestrator | {{DATE}} |
| 04 | Planner agent | Draft | Planner | {{DATE}} |
| 05 | Architect agent | Draft | Architect | {{DATE}} |
| 06 | Backend agent | Draft | Backend | {{DATE}} |
| 07 | Frontend agent | Draft | Frontend | {{DATE}} |
| 08 | QA agent | Draft | QA | {{DATE}} |
| 09 | Debug agent | Draft | QA/Debug | {{DATE}} |
| 10 | Security agent | Draft | Security | {{DATE}} |
| 11 | DevOps agent | Draft | DevOps | {{DATE}} |
| 12 | Reporter agent | Draft | Reporter | {{DATE}} |
| 13 | Agent communication | Draft | Orchestrator | {{DATE}} |
| 14 | Project memory | Draft | All | {{DATE}} |
| 15 | Workflow | Draft | Orchestrator | {{DATE}} |
| 16 | Repository structure | Draft | Architect | {{DATE}} |
| 17 | Coding standard | Draft | Architect | {{DATE}} |
| 18 | Testing standard | Draft | QA | {{DATE}} |
| 19 | Deployment index | Draft | DevOps | {{DATE}} |
| 20 | Roadmap | Draft | Planner | {{DATE}} |

Status values: `Draft`, `In review`, `Approved`, `Outdated`.

## Rules

- Keep this pack consistent with the 14 project documents.
- Do not duplicate content that already has a canonical document; link to it.
- Update the status tracker after every phase.
- No coding until the user has verified the mandatory documents in `docs/00-index.md` §2 and Gate 1 passes.
- Resolve critical unknowns with `[NEEDS CLARIFICATION: ...]`; never guess. Before marking a phase Done, run the converge check (`docs/agents/03-orchestrator.md`).
