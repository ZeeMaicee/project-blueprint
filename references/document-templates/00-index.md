# {{PROJECT_NAME}} — Project Index

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Created | {{DATE}} |
| Version | 0.1 |
| Status | Draft |
| Owner | [Fill: name/role] |

## 1. Project brief

| Item | Value |
|---|---|
| Problem | [Fill: what problem are we solving?] |
| Target users | [Fill: roles/personas] |
| Core value | [Fill: one sentence] |
| Tech stack | [Fill: FE / BE / DB / hosting / CI/CD / auth] |
| Deploy target | [Fill: cloud/provider/region] |
| Compliance | [Fill: e.g. UU PDP, GDPR, PCI-DSS, none] |
| Timeline | [Fill: milestones/dates] |

### Tech stack decisions

| Layer | Choice | Reason |
|---|---|---|
| Frontend | [Fill] | [Fill] |
| Backend | [Fill] | [Fill] |
| Database | [Fill] | [Fill] |
| Auth | [Fill] | [Fill] |
| Hosting | [Fill] | [Fill] |
| CI/CD | [Fill] | [Fill] |
| Observability | [Fill] | [Fill] |
| Backup/DR | [Fill] | [Fill] |

### Integrations

| Skill | Status | Used in | Notes |
|---|---|---|---|
| ui-ux-pro-max | Not asked | 09-uiux-spec.md, UI phases | Yes / Already installed / No / Not relevant |
| security-audit | Not asked | Gate 1 threat model, Gate 2 audit | Yes / Already installed / No |

## 2. Document tracker

| # | Document | File | Status | Owner | Updated |
|---|---|---|---|---|---|
| 1 | Business Requirement Document | 01-brd.md | Draft | | |
| 2 | Product Requirement Document | 02-prd.md | Draft | | |
| 3 | Software Requirement Specification | 03-srs.md | Draft | | |
| 4 | Software Architecture Document | 04-sad.md | Draft | | |
| 5 | High-Level Design | 05-hld.md | Draft | | |
| 6 | Low-Level Design | 06-lld.md | Draft | | |
| 7 | Database Design Document | 07-ddd.md | Draft | | |
| 8 | API Specification | 08-api-spec.md | Draft | | |
| 9 | UI/UX Specification | 09-uiux-spec.md | Draft | | |
| 10 | Technical Design Document | 10-tdd.md | Draft | | |
| 11 | Test Plan | 11-test-plan.md | Draft | | |
| 12 | Deployment Plan | 12-deployment-plan.md | Draft | | |
| 13 | Operations Runbook | 13-operations-runbook.md | Draft | | |
| 14 | Disaster Recovery Plan | 14-drp.md | Draft | | |

Status values: `Draft`, `In review`, `Approved`, `Outdated`, `N/A`.

## 3. Phase tracker

| Phase | File | Status | Started | Completed | Evidence |
|---|---|---|---|---|---|
| 01 | phases/phase-01-*.md | Not started | | | |

Status values: `Not started`, `In progress`, `Blocked`, `Done`.

## 4. Security gates

| Gate | Required before | Status | Evidence | Date |
|---|---|---|---|---|
| Gate 1 — Design | Coding starts | Not started | | |
| Gate 2 — Pre-deploy | Deployment | Not started | | |
| Gate 3 — Post-deploy | Done | Not started | | |

## 5. Decision log (ADR summary)

| ID | Decision | Options considered | Rationale | Date |
|---|---|---|---|---|
| ADR-01 | [Fill] | [Fill] | [Fill] | {{DATE}} |

## 6. Vibe coding pack

Agent orchestration documents live in `docs/agents/`. Start with `00-project-rules.md` and `15-workflow.md`; the pack index and status tracker are in `docs/agents/README.md`.

| Item | Value |
|---|---|
| Pack index | `docs/agents/README.md` |
| Rules | `docs/agents/00-project-rules.md` |
| Workflow | `docs/agents/15-workflow.md` |
| Roadmap | `docs/agents/20-roadmap.md` |

## 7. Change log

| Date | Change | By |
|---|---|---|
| {{DATE}} | Initial scaffold | Project Blueprint |
