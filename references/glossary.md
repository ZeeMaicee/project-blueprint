# Glossary — Plain-Language Map

Use this reference when explaining Project Blueprint to a user. Terms, headings, IDs, and status values stay canonical English in files and scripts; explain their meaning in the selected output language (`Bahasa Indonesia` or `English`) the first time they appear in a conversation or report.

## Project modes

| Mode | Plain meaning |
|---|---|
| Full blueprint | Every project document, the full agent pack, full discovery, and all gates |
| Lean mode | Core documents and core agent pack for small or solo projects; skipped documents are marked `N/A`; gates and sign-off stay mandatory |
| Custom subset | Starts from Full, then allows only `05-hld`, `06-lld`, `10-tdd`, `08-api-spec` (no API), and `09-uiux-spec` (no UI) to be marked `N/A`; keeps the full agent pack |

## Documents

| File | Plain meaning |
|---|---|
| `00-index.md` | Dashboard: project brief, scope contract, stage sign-offs, decisions, coverage map, trackers, gates, change requests |
| `01-brd.md` | Business Requirements Document — why the project exists, goals, priorities, risks |
| `02-prd.md` | Product Requirements Document — v1 scope, user stories, features, success metrics |
| `03-srs.md` | Software Requirements Specification — functional and non-functional requirements, security and compliance needs |
| `04-sad.md` | Software Architecture Document — components, stack, threat model, backup architecture, as-is baseline |
| `05-hld.md` | High-Level Design — modules, key flows, high-level interfaces |
| `06-lld.md` | Low-Level Design — components, detailed interfaces, implementation structure |
| `07-ddd.md` | Database Design Document — entities, ERD diagram, 3NF/BCNF normalization, retention |
| `08-api-spec.md` | API Specification — endpoints, contracts, errors, authentication, versioning |
| `09-uiux-spec.md` | UI/UX Specification — design sources, screen flows, page goals, forms, tokens, accessibility, SEO, analytics |
| `10-tdd.md` | Technical Design Document — algorithms, data structures, technical decisions and constraints |
| `11-test-plan.md` | Test Plan — test levels, compatibility matrix, exit criteria, existing test baseline |
| `12-deployment-plan.md` | Deployment Plan — environments, release steps, rollback, pre-deploy checks, web launch record |
| `13-operations-runbook.md` | Operations Runbook — monitoring, alerts, backups, restore, rollback, incident steps |
| `14-drp.md` | Disaster Recovery Plan — RTO/RPO, recovery steps, restore test schedule and evidence |

## Agent pack (in `docs/agents/`)

| File | Role |
|---|---|
| `README.md` | Pack index, reading order, and status tracker |
| `00-project-rules.md` | Non-negotiable rules for every agent |
| `01-system-overview.md` | Product and stack summary |
| `02-architecture.md` | Index pointing to `04-sad.md` and `05-hld.md` (no duplicated content) |
| `03-orchestrator.md` | Coordinates phases, dispatches work, enforces gates |
| `04-planner-agent.md` | Turns requirements into phases, tasks, acceptance criteria, and security checks |
| `05-architect-agent.md` | Owns architecture, design, and data-model decisions |
| `06-backend-agent.md` | Implements server, data, and API work |
| `07-frontend-agent.md` | Implements UI work from the UI/UX spec |
| `08-qa-agent.md` | Plans and runs tests, records evidence |
| `09-debug-agent.md` | Diagnoses failures without weakening tests or scope |
| `10-security-agent.md` | Reviews security requirements, diffs, and gate evidence |
| `11-devops-agent.md` | Owns CI/CD, deployment, monitoring, and backup/restore operations |
| `12-reporter-agent.md` | Writes status reports and phase summaries |
| `13-agent-communication.md` | Handoff format between agents |
| `14-project-memory.md` | Append-only decisions, lessons, constraints, risks, session handoffs |
| `15-workflow.md` | End-to-end execution loop and gates |
| `16-repository-structure.md` | Repository layout |
| `17-coding-standard.md` | Code conventions |
| `18-testing-standard.md` | Test conventions |
| `19-deployment.md` | Index pointing to `12-deployment-plan.md` |
| `20-roadmap.md` | Milestones and phase mapping |

## Markers and words

| Term | Meaning |
|---|---|
| `[Fill: ...]` | Template placeholder the agent must replace while writing the document |
| `[NEEDS CLARIFICATION: <question>]` | Critical unknown the agent must not guess; answer it and replace the marker |
| `[ASSUMPTION: <statement>]` | Non-critical default the agent chose; the user must confirm or change it |
| `[WAIVED: ...]` | Eligible residual exception with a named owner and expiry, recorded in `00-index.md` §2.4 |
| `Decisions to confirm` | `00-index.md` §2.4 table where the user initials every assumption and key decision |
| `Verification coverage map` | `00-index.md` §2.6 table listing every generated file, who verifies it, and when |
| `Definition of Ready` | Per-phase checklist that must be true before a phase may start |
| `Definition of Done` | Per-phase condition: tests pass, evidence recorded, converge verdict is `Converged`, memory updated |
| `Converged` | Code, tests, and docs match the phase intent; no open gaps remain |
| `As-is baseline` | The documented current state of existing design, documents, architecture, schema, API, or tests |
| `Output language` | User's choice (`Bahasa Indonesia` or `English`) recorded in `00-index.md`; drives prose and questions, not canonical labels |
| `Code efficiency` | Default for every implementation: reuse existing code and the standard library first, make the smallest readable diff in existing files, and leave no dead code, duplication, speculative abstraction, or "AI-style" boilerplate (hard rule 17; `AGENTS.md` → Code efficiency) |
| `Size trigger` | Review trigger before marking a task Done: ~150+ net new lines, a new file over ~200 lines, or a function over ~50 lines means simplify, or record in the task evidence why the size is required |

## Status values

| Value | Meaning |
|---|---|
| `Draft` | Document exists but is not ready for sign-off |
| `In review` | Document is being reviewed or clarified |
| `Approved` | Stage or document accepted by the user (recorded in `00-index.md` §2.3) |
| `Changes requested` | User asked for changes; the stage returns to its documents |
| `Pending` | Not yet verified in the coverage map |
| `Verified` | Covered by user verification or sign-off |
| `Agent-checked` | Checked by the agent or validator; allowed for agent/validator rows |
| `Not yet due` | Verification is due at a later stage or gate (for example, pre-execution until Stage 4 approval) |
| `N/A — lean mode` / `N/A — custom subset` | Document omitted by the selected mode |
| `N/A — no API` / `N/A — no UI` / `N/A — no web UI` | Condition does not apply to this project |
| `Prepared` / `Confirmed` | Pre-execution checklist signed by the agent / confirmed by the user |
| `Passed` / `Failed` | Gate result recorded with dated evidence |
| `In progress` / `Blocked` / `Done` | Active phase status; only one phase may be `In progress` |

## IDs and codes

| Code | Meaning |
|---|---|
| `BR-xx` / `FR-xx` / `NFR-xx` | Business requirement / functional requirement / non-functional requirement |
| `US-x` | User story |
| `AC-xx` / `SC-xx` | Acceptance criterion / security check in a phase file |
| `T-xxx` | Traceable task in a phase file |
| `TC-xx` / `CT-xx` | Test case / convergence task appended when code, tests, and docs do not match |
| `CR-xx` | Change request for out-of-scope or mode-changing work; needs user approval |
| `D-xx` | Decision or assumption row in `00-index.md` §2.4 Decisions to confirm |
| `SH-xx` | Session handoff entry in `docs/agents/14-project-memory.md` |
| `PRE-xxx` | Pre-execution readiness checklist item in `docs/checklists/pre-execution.md` (28 items) |
| `CHK-xxx` | Reviewer-owned requirements-quality checklist item in `docs/checklists/requirements.md` |
| `WL-01`–`WL-20` | Web launch checklist items in `docs/checklists/web-launch.md` |
| `G1-01`–`G1-15` | Gate 1 (before coding) checks; `G1-11` staged sign-off, `G1-12` consistency check, `G1-13` requirements checklist, `G1-14` execution readiness, `G1-15` web launch requirements |
| `VR-01`–`VR-12` | Gate 2 (before deploy) verification checks; `VR-10` deployment sign-off, `VR-11` final converge, `VR-12` memory audit |
| `WR-01` | Web launch checklist complete with evidence before deploy (projects with a web UI) |
| `PD-01`–`PD-09` | Gate 3 (post-deploy) checks; `PD-09` live web re-check |
| `Gate 1` / `Gate 2` / `Gate 3` | Design gate before coding / pre-deploy gate / post-deploy gate |
| `RTO` / `RPO` | Recovery time objective / recovery point objective |
| `3-2-1-1-0` | Backup rule: 3 copies, 2 media types, 1 offsite, 1 immutable or offline, 0 restore errors |
| `3NF` / `BCNF` | Database normalization levels |
| `MFA` / `2FA` | Multi-factor / two-factor authentication |
| `PRD`, `ERD`, `ADR`, `SaaS` | Product requirements document, entity-relationship diagram, architecture decision record, software as a service |

## Scripts and commands

| Command | What it does |
|---|---|
| `scripts/doctor.sh [project-dir]` | Checks the installation and, with a project path, the project's mode, language, and validation status |
| `scripts/scaffold.sh <dir> "<Name>" [--mode full\|lean]` | Generates `docs/`, `AGENTS.md`, checklists, and config files; skips existing files unless `FORCE=1` |
| `scripts/validate-docs.sh <project-dir> [--stage 1-4]` | Deterministic document checks: required files, placeholders, anchors, links, fences, exact `00-index.md` status tokens, secrets hygiene |
| `scripts/review-digest.sh <project-dir> [--stage 1-4]` | Lists `[ASSUMPTION]`, open `[NEEDS CLARIFICATION]`, unresolved placeholders, and malformed markers |
| `scripts/preflight.sh <project-dir> [--phase <file>] [--prepare \| --closeout]` | Checks execution readiness; `--prepare` validates the agent-prepared state before `G1-14`, final run must return `READY`; `--closeout` verifies every phase is Done with complete tasks, evidence, and handoff before Phase 5 |
| `scripts/upgrade.sh <project-dir> [--dry-run] [--quiet]` | Refreshes a project generated by an older scaffold: untouched files (matching `.project-blueprint.json`) update in place, version markers are refreshed, edited or legacy files get `<file>.blueprint-new` and are never overwritten; `--dry-run` writes nothing |
| `scripts/trace-report.sh <project-dir> [--strict] [--quiet]` | Prints requirement → phase task → AC/SC → test case → evidence coverage; errors on untraced FRs, undefined tags, unmapped AC/SC, unknown test requirements, and missing evidence paths; `--strict` turns warnings into failures |
| `examples/link-checker/` | Worked example: a finished Lean-mode project that passes validator, closeout preflight, and strict traceability report; see `examples/README.md` |
| `.project-blueprint.json` | Scaffold manifest at the project root: scaffold version, mode, and SHA-256 of every untouched template file (without the version marker); used by `upgrade.sh` |
| `<!-- project-blueprint: vX.Y.Z -->` | Version marker appended to every generated Markdown file; refreshed by `upgrade.sh` without changing user content |
| `default` / `default for the rest` | Accept recommended options for this round / remaining rounds, excluding Round 4 and Q0.2 |

## Phrases to use with users

| Instead of… | Say… |
|---|---|
| "Run `validate-docs.sh`" | "Let me check the documents for placeholders, broken links, and missing sections." |
| "G1-14 is pending" | "Execution readiness is not confirmed yet — you need to confirm the pre-execution checklist before coding starts." |
| "Mark `[NEEDS CLARIFICATION]`" | "I need one critical answer before I can write this safely." |
| "Lean mode marks 05/06/10 N/A" | "Lean mode skips the high-level design, low-level design, and technical design docs; the core docs and every security gate stay." |
| "Stage 2 is Approved" | "You approved the requirements and architecture stage; next I will fill quality and delivery." |
