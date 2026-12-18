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
| Project mode | [Fill: Full blueprint / Lean mode / Custom subset] |
| Target users | [Fill: roles/personas] |
| Core value | [Fill: one sentence] |
| Tech stack | [Fill: FE / BE / DB / hosting / CI/CD / auth] |
| Design source | [Fill: link or path to Figma, mockups, screenshots, design tokens, brand guide, or "None — new design"] |
| Existing docs & code | [Fill: links/paths to existing architecture, ERD, API spec, BRD/PRD, repository, or "None — new project"] |
| Deploy target | [Fill: cloud/provider/region] |
| Web presence | [Fill: public/indexed, private/noindex, mixed, N/A — no web UI] |
| Primary conversion goal | [Fill: contact/lead, purchase, sign-up/booking, N/A] |
| Contact channel | [Fill: WhatsApp/email/form, N/A] |
| Analytics | [Fill: tool and consent approach, or none] |
| Compliance | [Fill: e.g. UU PDP, GDPR, PCI-DSS, none] |
| Timeline | [Fill: milestones/dates] |

### 1.1 Scope boundaries

Agent-facing scope contract. The canonical business scope stays in `01-brd.md` §4 and `02-prd.md` §2; this table is what agents read before editing anything.

| Boundary | Content |
|---|---|
| In scope (v1) | [Fill: features, users, outcomes included] |
| Out of scope (v1) | [Fill: explicitly excluded] |
| Non-goals | [Fill: what the project will not become] |
| Allowed paths | [Fill: directories/files the agent may edit] |
| Read-only areas | [Fill: docs/infra/generated files, existing design files, reference docs, untouched code paths agents may read but not modify] |
| Forbidden actions | [Fill: production access, destructive DB, force-push, secret changes, deleting docs] |
| Approved dependencies/services | [Fill: approved libraries, APIs, cloud services, data stores] |
| Data boundaries | [Fill: PII, sensitive data, retention, what must never enter logs/memory] |

Change requests are recorded as `CR-xx` in the active phase file (or §8 for cross-phase changes) and approved by the user before implementation. See `docs/agents/00-project-rules.md` for the agent rules.

### 1.2 Tech stack decisions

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

### 1.3 Integrations

| Skill | Status | Used in | Notes |
|---|---|---|---|
| ui-ux-pro-max | Not asked | 09-uiux-spec.md, UI phases | Yes / Already installed / No / Not relevant / Skipped — existing design |
| security-audit | Not asked | Gate 1 threat model, Gate 2 audit | Yes / Already installed / No |

## 2. User verification checklist

The user verifies documents in **four ordered stages**. The AI must not fill a later stage's documents until the previous stage is signed off, must never present all 14 documents at once, and must not start coding (Phase 4) or any related stage until all four stages are Approved in the sign-off table (§2.3), every assumption and key decision in §2.4 Decisions to confirm is initialed by the user, and the verification coverage map (§2.6) has no unexplained `Pending` rows required for coding. Gate 1 passes only when the consistency check `G1-12`, the reviewer-owned requirements checklist `G1-13`, and execution readiness `G1-14` are complete and `docs/checklists/pre-execution.md` is confirmed.

Before each stage sign-off, run the clarify pass (`references/clarify.md`) on that stage's documents, the review digest (`scripts/review-digest.sh <project-dir> --stage <N>`), and the deterministic validator (`scripts/validate-docs.sh <project-dir> --stage <N>`); the full consistency check (`references/consistency-check.md`) runs before Stage 4 sign-off and again before coding if documents change. Marker semantics: `[Fill: ...]` is a template placeholder to replace, `[NEEDS CLARIFICATION: <question>]` is a critical unknown that must be answered or waived, and `[ASSUMPTION: <statement>]` is a non-critical default the user must confirm in §2.4 Decisions to confirm. Deterministic scans cover blueprint-managed Markdown only: `docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker `<!-- project-blueprint:scaffold -->`; repo-owned Markdown such as `CHANGELOG.md` and `vendor/` is not scanned. Use `.blueprintignore` or `--exclude` for legacy files under `docs/`, and `--include` to scan an extra file explicitly.

### 2.1 Staged user verification (blocking before coding)

Fill and present one stage at a time:

| Stage | # | Document | Why the user must verify it | Verified (date) |
|---|---|---|---|---|
| **Stage 1 — Business scope** (before derived documents) | 1 | `00-index.md` (project brief, tech stack, scope contract §1.1) | Scope, constraints, stack, and the agent-facing boundaries everything else traces back to | |
| Stage 1 — Business scope | 2 | `01-brd.md` | Business goals, priorities, and risks — only the user knows business truth | |
| Stage 1 — Business scope | 3 | `02-prd.md` | v1 scope and user stories — prevents building the wrong features | |
| **Stage 2 — Requirements & architecture** | 4 | `03-srs.md` | Requirements and non-functional needs (security, privacy, compliance) derived from the approved PRD | |
| Stage 2 — Requirements & architecture | 5 | `04-sad.md` | Architecture, threat model, and 3-2-1-1-0 backup design derived from the approved scope | |
| Stage 2 — Requirements & architecture | 6 | `05-hld.md` | Module breakdown, key flows, and high-level interfaces | |
| Stage 2 — Requirements & architecture | 7 | `06-lld.md` | Low-level design, components, and interfaces the code will follow | |
| Stage 2 — Requirements & architecture | 8 | `07-ddd.md` | ERD, 3NF/BCNF normalization, retention — expensive to change once data exists | |
| Stage 2 — Requirements & architecture | 9 | `08-api-spec.md` | API contract — expensive to change once frontend/partners integrate | |
| Stage 2 — Requirements & architecture | 10 | `09-uiux-spec.md` (if UI) | Existing design sources, screen flows, page goals/CTAs, forms, design system, accessibility, SEO metadata, analytics | |
| **Stage 3 — Quality & delivery** | 11 | `10-tdd.md` | Technical design decisions, algorithms, data structures, and implementation constraints | |
| Stage 3 — Quality & delivery | 12 | `11-test-plan.md` | Test expectations, compatibility matrix, and exit criteria | |
| Stage 3 — Quality & delivery | 13 | `12-deployment-plan.md` | Release steps, rollback, and pre-deploy checklist | |
| Stage 3 — Quality & delivery | 14 | `13-operations-runbook.md` | Monitoring, alerts, backup/restore operations, rollback, and incident procedures | |
| Stage 3 — Quality & delivery | 15 | `14-drp.md` | RTO/RPO, backup locations, restore procedure, and drill schedule | |
| **Stage 4 — Execution pack** | 16 | `docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md` | Agent rules, execution loop, and phase order the AI will follow | |
| Stage 4 — Execution pack | 17 | `AGENTS.md` | Instructions and commands the AI reads first in every session | |
| Stage 4 — Execution pack | 18 | Phase plan (`docs/phases/phase-*.md`) | Phase order, scope, traceable tasks, acceptance criteria, and security checks | |
| Stage 4 — Execution pack | 19 | `docs/checklists/requirements.md` | Reviewer-owned requirements-quality sign-off (`G1-13`) | |

Stage order is enforced: do not fill any Stage 2–4 document until Stage 1 is Approved; do not fill Stage 3 documents until Stage 2 is Approved; do not create the phase plan or finalize the execution pack (Stage 4) until Stage 3 is Approved. In Lean mode and Custom subset, documents marked `N/A` in the tracker are skipped; the stages and gates still apply to the generated, applicable documents. If a later stage changes an earlier document, update it and re-confirm its sign-off before coding.

### 2.2 Mandatory before the related stage

| Document | Required before | Why |
|---|---|---|
| `05-hld.md`, `06-lld.md` | Implementation phases (re-confirm if changed after Stage 2) | Module breakdown, key flows, low-level design, and interfaces the code will follow |
| `09-uiux-spec.md` | UI phases (re-confirm if changed after Stage 2) | Existing design sources, screen flows, page goals/CTAs, forms, design system, accessibility, SEO metadata, analytics |
| `10-tdd.md` | Coding / technical phases (re-confirm if changed after Stage 3) | Technical design decisions, algorithms, data structures, and implementation constraints |
| `11-test-plan.md` | QA / phase testing (re-confirm if changed after Stage 3) | Test expectations, compatibility matrix, and exit criteria |
| `12-deployment-plan.md` | Deployment (Gate 2; re-confirm if changed after Stage 3) | Release steps, rollback, pre-deploy checklist |
| `13-operations-runbook.md` | Deployment (Gate 2, with `12-deployment-plan.md`) | Monitoring, alerts, backup/restore operations, rollback, and incident procedures |
| `docs/checklists/web-launch.md` | Deployment (Gate 2, projects with a web UI) | Mobile, link, 404, contrast, form, privacy, SEO, analytics, and cross-browser checks (`WR-01`) |

### 2.3 Sign-off

Record each stage approval in order before moving on. A stage is complete only when its Decision is `Approved` and every generated, applicable document in it is marked `Verified`; documents marked `N/A` in the tracker are skipped, and `Changes requested` sends the stage back to its documents.

#### Stage approvals

| Stage | Decision (Pending / Approved / Changes requested) | Approved by | Date | Notes / changes requested |
|---|---|---|---|---|
| Stage 1 — Business scope | | | | |
| Stage 2 — Requirements & architecture | | | | |
| Stage 3 — Quality & delivery | | | | |
| Stage 4 — Execution pack | | | | |

#### Document sign-off

| Stage | Document | Decision | Approved by | Date | Notes / changes requested |
|---|---|---|---|---|---|
| 1 | `00-index.md` (project brief + scope contract) | | | | |
| 1 | `01-brd.md` | | | | |
| 1 | `02-prd.md` | | | | |
| 2 | `03-srs.md` | | | | |
| 2 | `04-sad.md` | | | | |
| 2 | `05-hld.md` | | | | |
| 2 | `06-lld.md` | | | | |
| 2 | `07-ddd.md` | | | | |
| 2 | `08-api-spec.md` | | | | |
| 2 | `09-uiux-spec.md` (if UI) | | | | |
| 3 | `10-tdd.md` | | | | |
| 3 | `11-test-plan.md` | | | | |
| 3 | `12-deployment-plan.md` | | | | |
| 3 | `13-operations-runbook.md` | | | | |
| 3 | `14-drp.md` | | | | |
| 4 | Core agent pack (`00-project-rules`, `15-workflow`, `20-roadmap`) | | | | |
| 4 | `AGENTS.md` | | | | |
| 4 | Phase plan (`docs/phases/phase-*.md`) | | | | |
| 4 | `docs/checklists/requirements.md` | | | | |

Stage decisions: `Pending`, `Approved`, `Changes requested`. Document decisions: `Pending`, `Verified`, `Changes requested`, `N/A` (skipped document). If changes are requested, update that stage's documents, re-run clarify and the relevant checks, re-ask the user, and re-record the sign-off in that stage's rows.

### 2.4 Waivers, resolved clarifications, and decisions to confirm

The user also reviews the reviewer-owned requirements-quality checklist `docs/checklists/requirements.md`. Record every waived item, accepted risk, or resolved critical ambiguity here. A waived `[NEEDS CLARIFICATION]` marker must be rewritten in the document as `[WAIVED: reason — approved by <name> on <date>]`.

| ID / Location | Item | Resolution | Approved by | Date |
|---|---|---|---|---|
| | | | | |

#### Decisions to confirm

List every `[ASSUMPTION: ...]` marker from the documents and every key non-obvious decision (scope, stack, auth, data, integrations, deploy, security, existing-asset handling) here for explicit user confirmation. Run `bash <skill-base-dir>/scripts/review-digest.sh <project-dir> --stage <N>` to print every assumption, open clarification, and unresolved placeholder for the current stage (use `--include` for extra files). The user initials each row; an assumption without initials is not approved and blocks sign-off.

| ID | Decision / assumption | Source (file §) | User initials | Date |
|---|---|---|---|---|
| D-01 | [Fill: assumption or key decision summary] | [Fill: file + section] | | |

### 2.5 Execution readiness (before Phase 4)

Complete `docs/checklists/pre-execution.md` and confirm it before the first line of code. Record the evidence here (`G1-14`).

| Check | Evidence | Confirmed by | Date |
|---|---|---|---|
| Pre-execution checklist complete | `docs/checklists/pre-execution.md` | | |
| Active phase passes Definition of Ready | `docs/phases/phase-01-*.md` | | |
| Test baseline and rollback defined | Phase file evidence table | | |
| Memory read and last handoff current | `docs/agents/14-project-memory.md` | | |

### 2.6 Verification coverage map

Every generated file, who verifies it, and when. `User` = the user reads and signs off in §2.3; `Agent` = the AI fills and self-checks the file; `Validator` = deterministic checks (`scripts/validate-docs.sh`, `scripts/preflight.sh`) plus the consistency check. Update each row as verification completes. In Lean mode, mark skipped rows `N/A — lean mode`. Before coding, every row must be `Verified`, `Agent-checked`, or `N/A — lean mode` — no unexplained `Pending` rows. Status values: `Pending`, `Verified`, `Agent-checked`, `Changes requested`, `N/A — lean mode`.

| File | Who verifies | Required before / when | Status |
|---|---|---|---|
| `docs/00-index.md` (brief, scope contract, trackers) | User + Validator | Stage 1 approval | Pending |
| `docs/01-brd.md` | User | Stage 1 approval | Pending |
| `docs/02-prd.md` | User | Stage 1 approval | Pending |
| `docs/03-srs.md` | User | Stage 2 approval | Pending |
| `docs/04-sad.md` | User | Stage 2 approval | Pending |
| `docs/05-hld.md` | User | Stage 2 approval | Pending |
| `docs/06-lld.md` | User | Stage 2 approval | Pending |
| `docs/07-ddd.md` | User | Stage 2 approval | Pending |
| `docs/08-api-spec.md` | User | Stage 2 approval | Pending |
| `docs/09-uiux-spec.md` | User | Stage 2 approval | Pending |
| `docs/10-tdd.md` | User | Stage 3 approval | Pending |
| `docs/11-test-plan.md` | User | Stage 3 approval | Pending |
| `docs/12-deployment-plan.md` | User | Stage 3 approval | Pending |
| `docs/13-operations-runbook.md` | User | Stage 3 approval | Pending |
| `docs/14-drp.md` | User | Stage 3 approval | Pending |
| `docs/checklists/requirements.md` | User | Stage 4 approval | Pending |
| `docs/checklists/pre-execution.md` | User + Agent | Before coding (G1-14) | Pending |
| `docs/checklists/web-launch.md` | User + Agent | Before deploy (Gate 2, web UI) | Pending |
| `docs/agents/README.md` | Agent | Stage 4 approval | Pending |
| `docs/agents/00-project-rules.md` | User + Validator | Stage 4 approval | Pending |
| `docs/agents/01-system-overview.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/02-architecture.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/03-orchestrator.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/04-planner-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/05-architect-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/06-backend-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/07-frontend-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/08-qa-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/09-debug-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/10-security-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/11-devops-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/12-reporter-agent.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/13-agent-communication.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/14-project-memory.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/15-workflow.md` | User + Validator | Stage 4 approval | Pending |
| `docs/agents/16-repository-structure.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/17-coding-standard.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/18-testing-standard.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/19-deployment.md` | Agent + Validator | Stage 4 approval | Pending |
| `docs/agents/20-roadmap.md` | User + Validator | Stage 4 approval | Pending |
| `docs/phases/phase-*.md` (phase plan) | User + Validator | Stage 4 approval | Pending |
| `README.md` | Agent + Validator | Stage 4 approval | Pending |
| `AGENTS.md` | User + Agent | Stage 4 approval | Pending |
| `.env.example` | Agent + Validator | Stage 4 approval | Pending |
| `.gitignore` | Validator | Stage 4 approval | Pending |

## 3. Document tracker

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

Status values: `Draft`, `In review`, `Approved`, `Outdated`, `N/A`. `N/A` in Lean mode marks documents that were not generated; upgrade to the Full blueprint through a `CR-xx` change request when they are needed.

Reviewer-owned requirements-quality checklist: `docs/checklists/requirements.md` (status: `Draft` → `Reviewed`; see §2). Execution-readiness checklist: `docs/checklists/pre-execution.md` (see §2.5). Web launch checklist: `docs/checklists/web-launch.md` (Gate 2 `WR-01`, Gate 3 `PD-09`; mark `N/A` for projects with no web UI).

## 4. Phase tracker

| Phase | File | Status | Started | Completed | Evidence |
|---|---|---|---|---|---|
| 01 | phases/phase-01-*.md | Not started | | | |

Status values: `Not started`, `In progress`, `Blocked`, `Done`. Phase 01 stays `Not started` until the user sign-off in §2.3 is complete and the pre-execution checklist in §2.5 is confirmed (`G1-14`). Before starting any phase, run the preflight check.

## 5. Security gates

| Gate | Required before | Status | Evidence | Date |
|---|---|---|---|---|
| Gate 1 — Design | Coding starts | Not started | | |
| Gate 2 — Pre-deploy (incl. web launch `WR-01` when a web UI exists) | Deployment | Not started | | |
| Gate 3 — Post-deploy (incl. live web re-check `PD-09`) | Done | Not started | | |

## 6. Decision log (ADR summary)

| ID | Decision | Options considered | Rationale | Date |
|---|---|---|---|---|
| ADR-01 | [Fill] | [Fill] | [Fill] | {{DATE}} |

Full decision records live in `docs/agents/14-project-memory.md` (context, options, consequences, status, evidence). This table is only a summary; keep them consistent.

## 7. Vibe coding pack

Agent orchestration documents live in `docs/agents/`. Start with `00-project-rules.md` and `15-workflow.md`; the pack index and status tracker are in `docs/agents/README.md` (Lean mode ships the core pack listed there).

| Item | Value |
|---|---|
| Pack index | `docs/agents/README.md` |
| Rules | `docs/agents/00-project-rules.md` |
| Workflow | `docs/agents/15-workflow.md` |
| Memory | `docs/agents/14-project-memory.md` |
| Roadmap | `docs/agents/20-roadmap.md` |

## 8. Change log

| Date | Change | By |
|---|---|---|
| {{DATE}} | Initial scaffold | Project Blueprint |

### Cross-phase change requests

| ID | Date | Request | Impact | Decision | Approved by | Applied in |
|---|---|---|---|---|---|---|
| CR-01 | [Fill] | [Fill] | [Fill] | [Fill] | [Fill] | [Fill] |
