# Link Checker — Project Index

| Field | Value |
|---|---|
| Project | Link Checker |
| Created | 2026-12-10 |
| Version | 1.0.0 |
| Status | Approved |
| Owner | Rina Pratama (docs maintainer) |

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-scanner.md`.

## 1. Project brief

| Item | Value |
|---|---|
| Problem | Maintainers publish Markdown with relative links that break silently after renames and heading changes |
| Project mode | Lean mode |
| Output language | English |
| Target users | Docs maintainers and contributors |
| Core value | Zero broken internal links before publishing, offline and in under 2 seconds |
| Tech stack | Python 3.11 stdlib CLI / no database / PyPI + GitHub Actions / OIDC trusted publishing |
| Design source | None — new design (CLI only) |
| Existing docs & code | None — new project |
| Deploy target | PyPI release from GitHub Actions (no hosted service) |
| Web presence | N/A — no web UI |
| Primary conversion goal | N/A |
| Contact channel | GitHub issues |
| Analytics | None — no telemetry |
| Compliance | None — no personal data processed; MIT license |
| Timeline | M1 2026-12-16, M2 2026-12-20, M3 launch review 2027-01-08 |

### 1.1 Scope boundaries

Agent-facing scope contract. The canonical business scope stays in `01-brd.md` §4 and `02-prd.md` §2; this table is what agents read before editing anything.

| Boundary | Content |
|---|---|
| In scope (v1) | Offline scan of Markdown files below a target directory; broken relative links, missing files, missing heading anchors; text and JSON reports; documented exit codes |
| Out of scope (v1) | External HTTP(S) checks, automatic link rewriting, GUI or editor plugin, hosted service, non-Markdown formats |
| Non-goals | Not a website crawler, not a CMS, not a link fixer |
| Allowed paths | `src/linkchecker/`, `tests/`, `docs/`, `pyproject.toml`, `README.md`, `LICENSE`, `.github/workflows/` |
| Read-only areas | `docs/00-index.md` sign-off tables without user approval, generated `docs/evidence/` files (append only), release tags |
| Forbidden actions | Production PyPI admin changes without MFA, force-push to `master`, committing secrets, deleting evidence or sign-off history |
| Approved dependencies/services | Python 3.11 standard library at runtime; `build` and `twine` only in the release job; GitHub Actions; PyPI trusted publishing |
| Data boundaries | No personal data, no telemetry; report paths are relative to the scan root; `.env` never committed (project needs no runtime env vars) |

Change requests are recorded as `CR-xx` in the active phase file (or §8 for cross-phase changes) and approved by the user before implementation. See `docs/agents/00-project-rules.md` for the agent rules.

### 1.2 Tech stack decisions

| Layer | Choice | Reason |
|---|---|---|
| Frontend | None — CLI text output | No web UI in scope |
| Backend | Python 3.11, standard library only | Preinstalled on target machines; zero runtime dependencies |
| Database | None — in-memory model, optional JSON report | Stateless scans; no data retention |
| Auth | No application login; OIDC trusted publishing for releases | Smallest release attack surface |
| Hosting | PyPI package + GitHub Releases | Standard distribution for Python CLIs |
| CI/CD | GitHub Actions (Linux + macOS, Python 3.11 and 3.12) | Free for public repositories; secret scanning built in |
| Observability | CLI summary line, exit codes, CI logs | Sufficient for a local tool; no telemetry |
| Backup/DR | Git mirrors + immutable release archive (3-2-1-1-0) | Protects source and releases |

### 1.3 Integrations

| Skill | Status | Used in | Notes |
|---|---|---|---|
| ui-ux-pro-max | No — lean mode | 09-uiux-spec.md, UI phases | No UI; document is N/A |
| security-audit | No — lean mode | Gate 1 threat model, Gate 2 audit | Threat model maintained in `04-sad.md` §6.3 |

## 2. User verification checklist

The user verifies documents in **four ordered stages**. The AI must not fill a later stage's documents until the previous stage is signed off, and must not start coding until all four stages are Approved in §2.3, every decision in §2.4 is initialed, and §2.6 has no unexplained `Pending` rows. Gate 1 passes only when `G1-12`, `G1-13`, and `G1-14` are complete and `docs/checklists/pre-execution.md` is confirmed.

### 2.1 Staged user verification (blocking before coding)

| Stage | # | Document | Why the user must verify it | Verified (date) |
|---|---|---|---|---|
| **Stage 1 — Business scope** (before derived documents) | 1 | `00-index.md` (project brief, tech stack, scope contract §1.1) | Scope, constraints, stack, and the agent-facing boundaries everything else traces back to | 2026-12-11 |
| Stage 1 — Business scope | 2 | `01-brd.md` | Business goals, priorities, and risks — only the user knows business truth | 2026-12-11 |
| Stage 1 — Business scope | 3 | `02-prd.md` | v1 scope and user stories — prevents building the wrong features | 2026-12-11 |
| **Stage 2 — Requirements & architecture** | 4 | `03-srs.md` | Requirements and non-functional needs derived from the approved PRD | 2026-12-12 |
| Stage 2 — Requirements & architecture | 5 | `04-sad.md` | Architecture, threat model, and 3-2-1-1-0 backup design | 2026-12-12 |
| Stage 2 — Requirements & architecture | 6 | `05-hld.md` | N/A — lean mode | N/A |
| Stage 2 — Requirements & architecture | 7 | `06-lld.md` | N/A — lean mode | N/A |
| Stage 2 — Requirements & architecture | 8 | `07-ddd.md` | Logical data model and report schema | 2026-12-12 |
| Stage 2 — Requirements & architecture | 9 | `08-api-spec.md` | N/A — no API | N/A |
| Stage 2 — Requirements & architecture | 10 | `09-uiux-spec.md` (if UI) | N/A — no UI | N/A |
| **Stage 3 — Quality & delivery** | 11 | `10-tdd.md` | N/A — lean mode | N/A |
| Stage 3 — Quality & delivery | 12 | `11-test-plan.md` | Test expectations and exit criteria | 2026-12-14 |
| Stage 3 — Quality & delivery | 13 | `12-deployment-plan.md` | Release steps, rollback, and pre-deploy checklist | 2026-12-14 |
| Stage 3 — Quality & delivery | 14 | `13-operations-runbook.md` | Operations, release, and incident procedures | 2026-12-14 |
| Stage 3 — Quality & delivery | 15 | `14-drp.md` | RTO/RPO, backup locations, restore procedure, drill schedule | 2026-12-14 |
| **Stage 4 — Execution pack** | 16 | `docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md` | Agent rules, execution loop, and phase order | 2026-12-14 |
| Stage 4 — Execution pack | 17 | `AGENTS.md` | Instructions and commands the AI reads first in every session | 2026-12-14 |
| Stage 4 — Execution pack | 18 | Phase plan (`docs/phases/phase-*.md`) | Phase order, traceable tasks, criteria, and security checks | 2026-12-14 |
| Stage 4 — Execution pack | 19 | `docs/checklists/requirements.md` | Reviewer-owned requirements-quality sign-off (`G1-13`) | 2026-12-14 |

### 2.2 Mandatory before the related stage

| Document | Required before | Why |
|---|---|---|
| `05-hld.md`, `06-lld.md` | Implementation phases (re-confirm if changed after Stage 2) | Skipped in Lean mode; recorded `N/A` in §2.3, §2.6, and §3 |
| `09-uiux-spec.md` | UI phases (re-confirm if changed after Stage 2) | N/A — no UI |
| `10-tdd.md` | Coding / technical phases (re-confirm if changed after Stage 3) | Skipped in Lean mode; recorded `N/A` |
| `11-test-plan.md` | QA / phase testing (re-confirm if changed after Stage 3) | Test expectations, baseline, and exit criteria |
| `12-deployment-plan.md` | Deployment (Gate 2; re-confirm if changed after Stage 3) | Release steps, rollback, pre-deploy checklist |
| `13-operations-runbook.md` | Deployment (Gate 2, re-confirm if changed after Stage 3) | Release, rollback, and incident procedures |
| `docs/checklists/web-launch.md` | Deployment (Gate 2, projects with a web UI) | N/A — no web UI |

### 2.3 Sign-off

#### Stage approvals

| Stage | Decision (Pending / Approved / Changes requested) | Approved by | Date | Notes / changes requested |
|---|---|---|---|---|
| Stage 1 — Business scope | Approved | Rina Pratama | 2026-12-11 | Scope and business requirements confirmed |
| Stage 2 — Requirements & architecture | Approved | Rina Pratama | 2026-12-12 | SRS, SAD, and logical data model confirmed; 05/06/08/09 N/A |
| Stage 3 — Quality & delivery | Approved | Rina Pratama | 2026-12-14 | Test, release, runbook, and DRP confirmed; 10 N/A |
| Stage 4 — Execution pack | Approved | Rina Pratama | 2026-12-14 | Agent pack, AGENTS.md, phase plan, and requirements checklist confirmed |

#### Document sign-off

| Stage | Document | Decision | Approved by | Date | Notes / changes requested |
|---|---|---|---|---|---|
| 1 | `00-index.md` (project brief + scope contract) | Verified | Rina Pratama | 2026-12-11 | — |
| 1 | `01-brd.md` | Verified | Rina Pratama | 2026-12-11 | — |
| 1 | `02-prd.md` | Verified | Rina Pratama | 2026-12-11 | — |
| 2 | `03-srs.md` | Verified | Rina Pratama | 2026-12-12 | — |
| 2 | `04-sad.md` | Verified | Rina Pratama | 2026-12-12 | — |
| 2 | `05-hld.md` | N/A | Rina Pratama | 2026-12-12 | Skipped by Lean mode |
| 2 | `06-lld.md` | N/A | Rina Pratama | 2026-12-12 | Skipped by Lean mode |
| 2 | `07-ddd.md` | Verified | Rina Pratama | 2026-12-12 | — |
| 2 | `08-api-spec.md` | N/A | Rina Pratama | 2026-12-12 | No API |
| 2 | `09-uiux-spec.md` (if UI) | N/A | Rina Pratama | 2026-12-12 | No UI |
| 3 | `10-tdd.md` | N/A | Rina Pratama | 2026-12-14 | Skipped by Lean mode |
| 3 | `11-test-plan.md` | Verified | Rina Pratama | 2026-12-14 | — |
| 3 | `12-deployment-plan.md` | Verified | Rina Pratama | 2026-12-14 | — |
| 3 | `13-operations-runbook.md` | Verified | Rina Pratama | 2026-12-14 | — |
| 3 | `14-drp.md` | Verified | Rina Pratama | 2026-12-14 | — |
| 4 | Core agent pack (`00-project-rules`, `15-workflow`, `20-roadmap`) | Verified | Rina Pratama | 2026-12-14 | — |
| 4 | `AGENTS.md` | Verified | Rina Pratama | 2026-12-14 | — |
| 4 | Phase plan (`docs/phases/phase-*.md`) | Verified | Rina Pratama | 2026-12-14 | — |
| 4 | `docs/checklists/requirements.md` | Verified | Rina Pratama | 2026-12-14 | — |

### 2.4 Waivers, resolved clarifications, and decisions to confirm

| ID / Location | Item | Resolution | Approved by | Date |
|---|---|---|---|---|
| | | | | |

#### Decisions to confirm

| ID | Decision / assumption | Source (file §) | User initials | Date |
|---|---|---|---|---|
| D-01 | Use Python 3.11 with the standard library only at runtime | `04-sad.md` §4 | RP | 2026-12-11 |
| D-02 | Stay offline: external URLs are out of scope for v1 | `02-prd.md` §2 | RP | 2026-12-11 |
| D-03 | No database; the JSON report is the only optional output artifact | `07-ddd.md` §1 | RP | 2026-12-12 |
| D-04 | Release to PyPI through GitHub OIDC trusted publishing, no stored token | `04-sad.md` §4 | RP | 2026-12-12 |
| D-05 | Mark 08-api-spec and 09-uiux-spec N/A because the product is a CLI | `02-prd.md` §10 | RP | 2026-12-12 |

### 2.5 Execution readiness (before Phase 4)

| Check | Evidence | Confirmed by | Date |
|---|---|---|---|
| Pre-execution checklist complete | `docs/checklists/pre-execution.md` | Rina Pratama | 2026-12-15 |
| Active phase passes Definition of Ready | `docs/phases/phase-01-scanner.md`, `docs/phases/phase-02-report-release.md` | Rina Pratama | 2026-12-15 |
| Test baseline and rollback defined | Phase files evidence tables; `docs/11-test-plan.md` §1.1 | Rina Pratama | 2026-12-15 |
| Memory read and last handoff current | `docs/agents/14-project-memory.md` SH-002 | Rina Pratama | 2026-12-15 |

### 2.6 Verification coverage map

| File | Who verifies | Required before / when | Status |
|---|---|---|---|
| `docs/00-index.md` (brief, scope contract, trackers) | User + Validator | Stage 1 approval | Verified |
| `docs/01-brd.md` | User | Stage 1 approval | Verified |
| `docs/02-prd.md` | User | Stage 1 approval | Verified |
| `docs/03-srs.md` | User | Stage 2 approval | Verified |
| `docs/04-sad.md` | User | Stage 2 approval | Verified |
| `docs/05-hld.md` | User | Stage 2 approval | N/A — lean mode |
| `docs/06-lld.md` | User | Stage 2 approval | N/A — lean mode |
| `docs/07-ddd.md` | User | Stage 2 approval | Verified |
| `docs/08-api-spec.md` | User | Stage 2 approval | N/A — no API |
| `docs/09-uiux-spec.md` | User | Stage 2 approval | N/A — no UI |
| `docs/10-tdd.md` | User | Stage 3 approval | N/A — lean mode |
| `docs/11-test-plan.md` | User | Stage 3 approval | Verified |
| `docs/12-deployment-plan.md` | User | Stage 3 approval | Verified |
| `docs/13-operations-runbook.md` | User | Stage 3 approval | Verified |
| `docs/14-drp.md` | User | Stage 3 approval | Verified |
| `docs/checklists/requirements.md` | User | Stage 4 approval | Verified |
| `docs/checklists/pre-execution.md` | User + Agent | Before coding (G1-14) | Verified |
| `docs/checklists/web-launch.md` | User + Agent | Before deploy (Gate 2, web UI) | N/A — no web UI |
| `docs/agents/README.md` | Agent | Stage 4 approval | Verified |
| `docs/agents/00-project-rules.md` | User + Validator | Stage 4 approval | Verified |
| `docs/agents/01-system-overview.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/02-architecture.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/03-orchestrator.md` | Agent + Validator | Stage 4 approval | Verified |
| `docs/agents/04-planner-agent.md` | Agent + Validator | Stage 4 approval | Verified |
| `docs/agents/05-architect-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/06-backend-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/07-frontend-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/08-qa-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/09-debug-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/10-security-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/11-devops-agent.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/12-reporter-agent.md` | Agent + Validator | Stage 4 approval | Verified |
| `docs/agents/13-agent-communication.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/14-project-memory.md` | Agent + Validator | Stage 4 approval | Verified |
| `docs/agents/15-workflow.md` | User + Validator | Stage 4 approval | Verified |
| `docs/agents/16-repository-structure.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/17-coding-standard.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/18-testing-standard.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/19-deployment.md` | Agent + Validator | Stage 4 approval | N/A — lean mode |
| `docs/agents/20-roadmap.md` | User + Validator | Stage 4 approval | Verified |
| `docs/phases/phase-*.md` (phase plan) | User + Validator | Stage 4 approval | Verified |
| `README.md` | Agent + Validator | Stage 4 approval | Verified |
| `AGENTS.md` | User + Agent | Stage 4 approval | Verified |
| `.env.example` | Agent + Validator | Stage 4 approval | Verified |
| `.gitignore` | Validator | Stage 4 approval | Verified |

## 3. Document tracker

| # | Document | File | Status | Owner | Updated |
|---|---|---|---|---|---|
| 1 | Business Requirement Document | 01-brd.md | Approved | Rina Pratama | 2026-12-11 |
| 2 | Product Requirement Document | 02-prd.md | Approved | Rina Pratama | 2026-12-11 |
| 3 | Software Requirement Specification | 03-srs.md | Approved | Dewi Lestari | 2026-12-12 |
| 4 | Software Architecture Document | 04-sad.md | Approved | Dewi Lestari | 2026-12-12 |
| 5 | High-Level Design | 05-hld.md | N/A | — | 2026-12-12 |
| 6 | Low-Level Design | 06-lld.md | N/A | — | 2026-12-12 |
| 7 | Database Design Document | 07-ddd.md | Approved | Dewi Lestari | 2026-12-12 |
| 8 | API Specification | 08-api-spec.md | N/A | — | 2026-12-12 |
| 9 | UI/UX Specification | 09-uiux-spec.md | N/A | — | 2026-12-12 |
| 10 | Technical Design Document | 10-tdd.md | N/A | — | 2026-12-14 |
| 11 | Test Plan | 11-test-plan.md | Approved | Dewi Lestari | 2026-12-14 |
| 12 | Deployment Plan | 12-deployment-plan.md | Approved | Dewi Lestari | 2026-12-14 |
| 13 | Operations Runbook | 13-operations-runbook.md | Approved | Dewi Lestari | 2026-12-14 |
| 14 | Disaster Recovery Plan | 14-drp.md | Approved | Dewi Lestari | 2026-12-14 |

Reviewer-owned requirements-quality checklist: `docs/checklists/requirements.md` (status: `Reviewed`). Execution-readiness checklist: `docs/checklists/pre-execution.md` (§2.5). Web launch checklist: `docs/checklists/web-launch.md` (`N/A — no web UI`).

## 4. Phase tracker

| Phase | File | Status | Started | Completed | Evidence |
|---|---|---|---|---|---|
| 01 | phases/phase-01-scanner.md | Done | 2026-12-15 | 2026-12-16 | `docs/evidence/phase-01-tests.txt` (8 tests, 0 failures) |
| 02 | phases/phase-02-report-release.md | Done | 2026-12-17 | 2026-12-20 | `docs/evidence/phase-02-tests.txt` (14 tests, 0 failures) |

## 5. Security gates

| Gate | Required before | Status | Evidence | Date |
|---|---|---|---|---|
| Gate 1 — Design | Coding starts | Passed | G1-12 consistency report `docs/evidence/g1-12-consistency.md` | 2026-12-15 |
| Gate 2 — Pre-deploy (incl. web launch `WR-01` when a web UI exists) | Deployment | Not started | | |
| Gate 3 — Post-deploy (incl. live web re-check `PD-09`) | Done | Not started | | |

## 6. Decision log (ADR summary)

| ID | Decision | Options considered | Rationale | Date |
|---|---|---|---|---|
| ADR-01 | Python 3.11 stdlib-only CLI, no database, JSON report | Node.js, Go; SQLite cache | Zero runtime dependencies; stateless scan; audience already uses Python | 2026-12-12 |

Full decision records live in `docs/agents/14-project-memory.md`.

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
| 2026-12-10 | Initial scaffold | Project Blueprint |
| 2026-12-20 | Closeout: all phases Done, evidence linked | Dewi Lestari |

### Cross-phase change requests

| ID | Date | Request | Impact | Decision | Approved by | Applied in |
|---|---|---|---|---|---|---|
| | | | | | | |

<!-- project-blueprint: v1.14.0 -->
