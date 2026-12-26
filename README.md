# Project Blueprint

[![CI](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml/badge.svg)](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[Website](https://zeemaicee.github.io/project-blueprint/) | English | [Bahasa Indonesia](README.id.md)

**Quick links:** [Quick start](QUICKSTART.md) · [Glossary](references/glossary.md) · [Install](#install) · [Usage](#usage) · [Troubleshooting](#troubleshooting) · [Support](#support)

A portable Agent Skill that turns a project idea — or an existing design, architecture, or codebase — into a documented, secure, sequentially executable plan — **before** code is written.

It generates a complete documentation suite, an `AGENTS.md` for AI agents, a scope contract, a pre-execution readiness checklist, an evidence-linked project memory, a reviewer-owned requirements checklist, and a phased execution plan with mandatory security gates. It also checks the documents for ambiguity, cross-document consistency, and docs-to-code convergence. It works for greenfield projects and brownfield projects alike: when screen designs, brand guidelines, architecture documents, or an existing repository already exist, they are recorded as source of truth and extended instead of redesigned or rebuilt. Works in OpenCode, Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, Antigravity, and any other harness that supports the `SKILL.md` format.

## Start here

1. **Install** the skill and the optional slash command — see [Install](#install).
2. **Run** `/project-blueprint <your request>` or a natural-language prompt — see [Usage](#usage).
3. **Follow the checkpoints**: answer discovery, approve one stage at a time, confirm execution readiness, then build one phase at a time.

[QUICKSTART.md](QUICKSTART.md) walks through install, your first run, the four sign-off stages, and troubleshooting in about five minutes. Check an installation with `bash scripts/doctor.sh`, or a generated project with `bash scripts/doctor.sh <project-dir>`; the last line should be `Result: OK`.

## What it does

| Phase | Output |
|---|---|
| 0. Discovery | Project mode (Full, Lean, or Custom subset), project brief, confirmed tech stack, constraints, compliance, existing assets (design, docs, code) intake |
| 1. Scaffold | `docs/` skeleton, 3 checklists, `docs/design/`, `AGENTS.md`, `.env.example`, `.gitignore` |
| 2. Documents | Four ordered stages: business scope (Stage 1), requirements & architecture (Stage 2), quality & delivery (Stage 3), execution pack (Stage 4). Each stage is filled, clarified, checked, and signed off before the next; 14 project documents + 21-doc vibe coding agent pack with marker discipline (`[Fill]`, `[NEEDS CLARIFICATION]`, `[ASSUMPTION]`); scope boundaries (`00-index.md` §1.1) and initial project memory |
| 2.5. Clarify & consistency check | Per-stage clarify (up to 5 targeted questions), scoped `validate-docs.sh --stage <N>` and `review-digest.sh --stage <N>`, full consistency check before Stage 4 sign-off, reviewer requirements checklist |
| 3. Phase plan | Numbered phase files with traceable tasks (`T-001 [P] [FR-xx] [path]`), tests-first order, checkpoints, MVP-first slices; Definition of Ready, pre-execution checklist (`G1-14`), `preflight.sh` |
| 4. Execution | One phase at a time; scope guard with `CR-xx` change requests; memory read/handoff per session; converge check appends remaining gaps as `CT-xx` tasks before a phase is Done |
| 5. Pre-deploy gate | Reduce attack surface, harden access, visibility & recovery, final converge verdict, memory audit (`VR-12`), web launch checklist for web UIs (`WR-01`) |
| 6. Post-deploy gate | Restore drill (0 errors), monitoring, runbook & DRP verified, live web re-check (`PD-09`), deploy recorded in memory |

## Choose your path

| I want to… | Start with | What happens |
|---|---|---|
| Start from an idea | `/project-blueprint Start a new project: …` | Full or Lean discovery, then staged documents |
| Extend an existing repository | `/project-blueprint Document and extend this repo: …` (run from the repo root) | Existing files are skipped and never overwritten; current code, schema, API, and tests become the as-is baseline |
| Use an existing design or brand | Include the Figma link, screenshots, or brand guide in your message | The existing design becomes the visual source of truth in `09-uiux-spec.md` and is never redesigned |
| Continue previous work | `/project-blueprint Continue this blueprint` | Reads `docs/00-index.md`, checklists, and project memory, then names the next pending step |
| Create only specific documents | `/project-blueprint Write a PRD, ERD, and architecture for this idea` | Runs discovery, then fills the requested documents inside the staged workflow |
| Plan or execute a phase | `/project-blueprint Break the work into phases and prepare phase 1` | Checks stage sign-offs, builds the phase plan, prepares readiness, and waits for `G1-14` |
| Check deploy readiness | `/project-blueprint Verify deploy readiness for this project` | Runs the consistency review, Gate 2 checks, and (for web UIs) the web launch checklist |

## When not to use

Project Blueprint is deliberately thorough: it is a documentation and verification workflow, not a code generator. Skip it, or use Lean mode only, when:

- You want a quick one-off script, a throwaway prototype, or a spike that will be deleted — the staged sign-off and phase files cost more than the code.
- The work is a small fix (typo, dependency bump, one-line bug fix) in an existing repository — use the repository's normal issue and pull-request flow.
- Nobody will write or maintain the code — the scaffold and gates only pay off when implementation follows.
- Your organization already mandates a process and templates that conflict with this one — keep yours and borrow only the checklists or conventions that fit.
- You need legal certification, penetration testing, an uptime SLA, or runtime protection — the skill structures requirements and security gates, but it is not an audit, legal review, or hosting service.
- You need a fully unattended pipeline with no human available to sign off — the four staged approvals and `G1-14` confirmation are mandatory and are never auto-approved.

## Project modes

Discovery Round 0 asks two questions together: Q0.1 `How much documentation should this project get?` with three choices, and Q0.2 the output language (`Bahasa Indonesia` or `English`, no default). Each mode is also available directly: mention "lean mode" in your prompt to skip the mode question, or pass `--mode lean` to the scaffold.

| Mode | What you get | Discovery | Security gates & user verification |
|---|---|---|---|
| **Full blueprint** (Recommended, default) | 14 project documents + index, 21-document agent pack + index, 3 checklists | All rounds (1A–5D + 6) | Mandatory |
| **Lean mode** | Core documents + index: `00-index`, `01-brd`, `02-prd`, `03-srs`, `04-sad`, `07-ddd`, `08-api-spec`*, `09-uiux-spec`*, `11-test-plan`, `12-deployment-plan`, `13-operations-runbook`, `14-drp`; core agent pack (`README`, `00-project-rules`, `03-orchestrator`, `04-planner-agent`, `12-reporter-agent`, `14-project-memory`, `15-workflow`, `20-roadmap`). Skipped docs (`05-hld`, `06-lld`, `10-tdd`) are tracked as `N/A` in `00-index.md`. | Core rounds only; Round 4 and 5A–5B skipped and recorded with defaults: no optional skills, solo, monorepo, dev + production, simple recreate | Mandatory |
| **Custom subset** | Start from Full and record `Custom subset`. Only 05, 06, 10, 08 (no API) and 09 (no UI) may be `N/A` | As needed | Mandatory in every mode. Missing core evidence keeps the project in draft |

\* In Lean or Custom, record `N/A` for 08 without an API and for 09 without a UI. Update §2.3, §2.6 and §3 together. Full retains both documents and explains any inapplicable features inside them. For a clearly small or solo project, Round 0 moves `Lean mode` first and marks it `(Recommended)` so the generated documents are realistically read in full; otherwise `Full blueprint` stays recommended. Lean mode is deterministic: `scripts/scaffold.sh <dir> "<Name>" --mode lean` generates the lean set, and `validate-docs.sh` reads `Project mode` from `00-index.md` to require only the documents generated by that mode. Upgrading from Lean to Full later is a `CR-xx` change request that adds the skipped documents.

## Language

Round 0 asks Q0.2 together with the project mode: should the remaining questions, generated documents, reports, and phase summaries use `Bahasa Indonesia` or `English`? The answer is recorded as `Output language` in the Project brief (`docs/00-index.md`). It has no recommended option, so `default` never answers it and it is never guessed; if the first message already states a language, that answer is confirmed in the summary. Questions before Q0.2 use the language of the first message.

After Q0.2, document prose, question prompts, option descriptions, reports, and phase summaries use the selected output language. Template headings, table headers, canonical field labels (`Project mode`, `Output language`), status values, markers, IDs, document codes, filenames, and deterministic script output stay canonical English so agents, scripts, and tools can parse them consistently.

## Existing design, docs, and code

The skill is not limited to greenfield projects. Discovery Round 1C asks explicitly what already exists — screen designs or brand assets, architecture or product documents, and an existing repository — with no recommended default, so nothing is guessed. When assets exist, the skill asks for links, exports, or paths and records them in `docs/00-index.md` (`Design source`, `Existing docs & code`).

- **Existing design or brand** — mockups, Figma, design tokens, or brand guidelines become the visual source of truth in `docs/09-uiux-spec.md` §9: their tokens, typography, components, and brand assets are extracted into §10–§14 instead of reinvented. The skill does not redesign or restyle them; contrast and accessibility problems are recorded as findings. `ui-ux-pro-max` is skipped by default so it cannot replace the existing design.
- **Existing architecture or product docs** — the current state is recorded as an as-is baseline (`docs/04-sad.md` §1.1), existing schema and API contracts feed `07-ddd.md` and `08-api-spec.md`, and new or changed parts are marked to-be.
- **Existing repository** — run the scaffold from the repository root: existing files are skipped and never overwritten (`FORCE=1` only with explicit approval). The baseline test/build result is recorded in `docs/11-test-plan.md` §1.1, existing paths are listed in the scope contract, and phases extend what already works instead of rebuilding it. Deterministic scans cover blueprint-managed Markdown only, so repo-owned files (`CHANGELOG.md`, `vendor/`, unsentineled root `README.md`/`AGENTS.md`) do not cause false positives; use `.blueprintignore` or `--exclude` for legacy Markdown under `docs/`, and `--include` to scan an extra file explicitly.
- **Local files** — shared design references can be stored in `docs/design/` with the user's consent; never commit secrets, customer data, or PII.

Existing assets are read-only unless the scope contract allows edits, and no existing design or code is rewritten from scratch without explicit user approval.

## Generated documents

| # | Document | File |
|---|---|---|
| 0 | Project Index & Trackers | `00-index.md` |
| 1 | Business Requirement Document | `01-brd.md` |
| 2 | Product Requirement Document | `02-prd.md` |
| 3 | Software Requirement Specification | `03-srs.md` |
| 4 | Software Architecture Document (with as-is baseline) | `04-sad.md` |
| 5 | High-Level Design | `05-hld.md` |
| 6 | Low-Level Design | `06-lld.md` |
| 7 | Database Design Document (with ERD) | `07-ddd.md` |
| 8 | API Specification | `08-api-spec.md` |
| 9 | UI/UX Specification (with existing design sources) | `09-uiux-spec.md` |
| 10 | Technical Design Document | `10-tdd.md` |
| 11 | Test Plan (with existing test baseline) | `11-test-plan.md` |
| 12 | Deployment Plan | `12-deployment-plan.md` |
| 13 | Operations Runbook | `13-operations-runbook.md` |
| 14 | Disaster Recovery Plan | `14-drp.md` |

Scaffold also creates the reviewer-owned requirements-quality checklist at `docs/checklists/requirements.md`, the agent-owned, user-confirmed execution-readiness checklist at `docs/checklists/pre-execution.md`, and the web launch checklist at `docs/checklists/web-launch.md` (for projects with a web UI; mark `N/A` otherwise).

## Vibe coding pack

Generated into `docs/agents/` alongside the project documents. It keeps multi-agent/vibe coding directed: each agent has a role, a handoff contract, and evidence requirements.

| # | Document | File |
|---|---|---|
| 0 | Pack index | `agents/README.md` |
| 1 | Project rules | `agents/00-project-rules.md` |
| 2 | System overview | `agents/01-system-overview.md` |
| 3 | Architecture index | `agents/02-architecture.md` |
| 4 | Orchestrator | `agents/03-orchestrator.md` |
| 5 | Planner agent | `agents/04-planner-agent.md` |
| 6 | Architect agent | `agents/05-architect-agent.md` |
| 7 | Backend agent | `agents/06-backend-agent.md` |
| 8 | Frontend agent | `agents/07-frontend-agent.md` |
| 9 | QA agent | `agents/08-qa-agent.md` |
| 10 | Debug agent | `agents/09-debug-agent.md` |
| 11 | Security agent | `agents/10-security-agent.md` |
| 12 | DevOps agent | `agents/11-devops-agent.md` |
| 13 | Reporter agent | `agents/12-reporter-agent.md` |
| 14 | Agent communication | `agents/13-agent-communication.md` |
| 15 | Project memory (ADRs, lessons, constraints, session handoffs, archive) | `agents/14-project-memory.md` |
| 16 | Workflow | `agents/15-workflow.md` |
| 17 | Repository structure | `agents/16-repository-structure.md` |
| 18 | Coding standard | `agents/17-coding-standard.md` |
| 19 | Testing standard | `agents/18-testing-standard.md` |
| 20 | Deployment index | `agents/19-deployment.md` |
| 21 | Roadmap | `agents/20-roadmap.md` |

`agents/02-architecture.md` and `agents/19-deployment.md` are indexes that point to the canonical `04-sad.md`/`05-hld.md` and `12-deployment-plan.md`, so content is not duplicated.

## Quality workflow

These checks run before each stage sign-off, before code is written, and before a phase is called done:

- **Scope guard** — `references/scope-guard.md` defines the skill's own scope, the agent-facing scope contract in `docs/00-index.md` §1.1 (allowed paths, read-only areas, forbidden actions, approved dependencies), scope-creep signals, and the `CR-xx` change-request protocol.
- **Marker discipline** — `[Fill: ...]` is a placeholder to replace, `[NEEDS CLARIFICATION: <question>]` marks a critical unknown the AI must not guess, `[ASSUMPTION: <statement>]` marks a non-critical default. Only non-mandatory residual exceptions with a named owner and expiry may be marked `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4. Every `[ASSUMPTION]` and key decision is listed in §2.4 **Decisions to confirm** and initialed by the user; unconfirmed assumptions block sign-off.
- **Efficient code** — hard rule 17 keeps generated code from looking generic or bloated: the agent must reuse existing code and the standard library first, make the smallest readable diff in existing files, and avoid speculative abstractions, wrappers, dead code, narrating comments, and thousands of lines where a few clear ones suffice. A size trigger (~150+ net new lines, a new file over ~200 lines, a function over ~50 lines) forces a simplification review or a recorded justification, and the converge check and QA flag duplication and dead code. Concise never overrides validation, error handling, typing, accessibility, security, or tests. See `AGENTS.md` → Code efficiency and `docs/agents/17-coding-standard.md` §3.1.
- **Review digest** — `scripts/review-digest.sh <project-dir> [--stage <1-4>]` prints every `[ASSUMPTION]`, `[NEEDS CLARIFICATION]`, and unresolved placeholder in the current stage so nothing is silently guessed before sign-off. Use `--include` for an extra file or directory, `--exclude` for glob patterns, and `.blueprintignore` for permanent excludes.
- **Scan scope** — deterministic scans cover blueprint-managed Markdown only: `docs/` (excluding `docs/design/*` and vendor/build directories) plus root `README.md` and `AGENTS.md` while they carry `<!-- project-blueprint:scaffold -->`. Repo-owned Markdown such as `CHANGELOG.md`, `vendor/`, and legacy root files is not scanned; add `.blueprintignore` or `--exclude` for legacy files under `docs/`, or `--include` to scan an extra file deliberately.
- **Clarify** — runs on each stage's documents across 10 ambiguity categories and asks at most 5 high-impact questions with selectable options (in batches of at most 3), then writes the answers back.
- **Consistency check** — `scripts/validate-docs.sh <project-dir> [--stage <1-4>]` deterministically checks required files, unresolved placeholders, code fences, required Mermaid/hard-rule anchors, scope contract, verification assets (§2.4 Decisions to confirm, §2.6 coverage map), exact status tokens in `docs/00-index.md` §2.6, §4 and §5, execution-readiness record, checklists, memory handoff, relative Markdown links, and `.env` hygiene. `--stage` limits Markdown scanning to the cumulative blueprint documents through that sign-off stage. The manual read-only pass checks duplication, ambiguity, underspecification, hard-rule alignment, coverage gaps, and inconsistency, with a severity report (CRITICAL → LOW).
- **Preflight** — `scripts/preflight.sh` deterministically checks execution readiness before the first line of code: validator clean, scope contract present, checklist complete and signed off, active phase has traceable tasks/AC/SC, memory handoff present. After the last phase is Done, `--closeout` checks that every phase row and file is Done with dates and evidence, every task/AC/SC is checked, the latest handoff covers the last phase, and local web-launch evidence exists; Gate 2 and Gate 3 stay separate deploy gates. It never replaces the user's confirmation.
- **Template upgrade** — `scripts/upgrade.sh <project-dir> [--dry-run]` refreshes a project generated by an older scaffold. `VERSION` is the skill's single source of truth; `scaffold.sh` ends every generated Markdown file with `<!-- project-blueprint: vX.Y.Z -->` and writes `.project-blueprint.json`, which records the scaffold version and the SHA-256 of every untouched template file (excluding the version marker). Files that still match their manifest hash are updated in place, version markers are refreshed without touching user content, and edited files are never overwritten — the new template is written next to them as `<file>.blueprint-new` for manual merge. Projects without a manifest (older scaffolds) are treated as customized. `--dry-run` prints the plan and diffs and writes nothing; missing files are reported, not recreated.
- **Traceability report** — `scripts/trace-report.sh <project-dir> [--strict]` prints the requirement → phase task → acceptance/security criterion → test case → evidence matrix. Errors: an FR without a phase task, a task tag pointing to an undefined ID, an AC/SC without a task or evidence row, a test case referencing an unknown requirement, and a completed evidence row citing a file path that does not exist. Warnings — an FR listed in only one document, an NFR with no task or test case, a BR not linked to any FR — fail only with `--strict`; NFR rows marked `N/A` (for example web quality NFRs in a non-web project) are reported as `N/A`, not as gaps.
- **Converge** — before a phase is marked Done (and once more before Gate 2), compares code, tests, and docs with the phase intent and appends remaining gaps as `CT-xx` tasks. Existing tasks are never rewritten.
- **Project memory** — `references/memory-protocol.md` defines how agents read memory at session start, write decisions/lessons/handoffs, keep entries evidence-linked, compact/archive old entries, and audit memory before Gate 2 (`VR-12`).

Run full consistency before Stage 4 approval, before coding, and before Gate 2. Repeat after changes. Exclusions apply only to extra Markdown. Preserve canonical headings, table headers, field labels, IDs and status values when translating content. Round 4 requires separate explicit consent for each integration. Defaults never grant permission. Lean records `No — lean mode` for both.

Use the `SKILL_DIR` and `PROJECT_DIR` printed by the scaffold. Replace the example phase with its real filename.

```sh
# Deterministic document checks on a generated project
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR"

# Scoped checks before Stage 1 sign-off
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage 1
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage 1

# Print every [ASSUMPTION], open clarification, and unresolved placeholder
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR"

# Scan extra files or skip legacy Markdown under docs/
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --include notes/legacy.md --exclude "docs/legacy/*"

# Execution-readiness check before Phase 4
PHASE=phase-01-setup.md
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare
# After PREPARED, record G1-14 confirmation, §2.5, §2.6 and Gate 1 with G1-12 evidence.
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"

# Closeout check once every phase is Done (Gate 2 and Gate 3 stay separate)
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout

# Refresh a project generated by an older scaffold (never overwrites your edits)
bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run
bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"

# Requirement → task → test → evidence traceability
bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict
```

New projects should be a Git repository before the first edit (`git init && git add -A && git commit -m "chore: scaffold"`). Without Git, `validate-docs.sh` warns that tracked `.env`-style files cannot be checked.

See [`references/clarify.md`](references/clarify.md), [`references/consistency-check.md`](references/consistency-check.md), [`references/scope-guard.md`](references/scope-guard.md), [`references/memory-protocol.md`](references/memory-protocol.md), [`references/converge.md`](references/converge.md), [`references/checklists/requirements.md`](references/checklists/requirements.md), [`references/checklists/pre-execution.md`](references/checklists/pre-execution.md), and [`references/checklists/web-launch.md`](references/checklists/web-launch.md).

## Worked example

[`examples/link-checker`](examples/link-checker) is a complete Lean-mode project for a fictional but realistic Python 3.11 CLI that checks Markdown links. It covers every stage sign-off, `N/A` API/UI documents and web NFRs, traceable tasks, completed evidence files, project memory, and closeout while leaving Gate 2 and Gate 3 `Not started`. [`examples/README.md`](examples/README.md) lists what to read first and how to verify it:

```sh
bash scripts/validate-docs.sh examples/link-checker
bash scripts/preflight.sh examples/link-checker --closeout
bash scripts/trace-report.sh examples/link-checker --strict
bash scripts/upgrade.sh examples/link-checker --dry-run
```

## User verification before coding

The generated project verifies documents in **four ordered stages** recorded in `docs/00-index.md` §2.1–§2.3 (also echoed in `README.md`, `AGENTS.md`, and a banner on each key document). The AI fills and presents one stage at a time — never all 14 documents at once — and waits for the user's explicit approval before filling a later stage's documents. The reviewer-owned checklist `docs/checklists/requirements.md` is reviewed in Stage 4.

| Stage | Documents the user verifies | Unlocks |
|---|---|---|
| Stage 1 — Business scope | `00-index.md` (project brief + scope contract §1.1), `01-brd.md`, `02-prd.md` | Filling derived documents (Stage 2) |
| Stage 2 — Requirements & architecture | `03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Filling delivery documents (Stage 3) |
| Stage 3 — Quality & delivery | `10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Creating the phase plan and execution pack (Stage 4) |
| Stage 4 — Execution pack | `00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, `AGENTS.md`, the phase plan (`docs/phases/phase-*.md`), and `docs/checklists/requirements.md` | Coding (Phase 4), after execution readiness |

Before each stage sign-off, clarify resolves critical markers, the scoped validator passes (`validate-docs.sh <project-dir> --stage <N>`), and the digest is reviewed (`review-digest.sh <project-dir> --stage <N>`). Before Stage 4 approval, the full consistency check must have zero open CRITICAL/HIGH findings. Approvals are recorded in `docs/00-index.md` §2.3 as **Stage approvals** and **Document sign-off** tables; waivers and resolved clarifications are recorded in §2.4, along with **Decisions to confirm** — the user initials every `[ASSUMPTION]` and key decision there. If changes are requested, that stage's documents are updated, re-checked, re-confirmed, and the coverage map refreshed.

Before the related stage (re-confirm if changed after its stage):

| When | Documents the user must verify |
|---|---|
| Before implementation phases | `05-hld.md`, `06-lld.md` |
| Before UI phases | `09-uiux-spec.md` (including existing design sources in §9) |
| Before technical coding | `10-tdd.md` |
| Before QA | `11-test-plan.md` |
| Before deploy (Gate 2) | `12-deployment-plan.md`, `13-operations-runbook.md`, and, for projects with a web UI, `docs/checklists/web-launch.md` (`WR-01`) |

The verification coverage map in `docs/00-index.md` §2.6 lists every generated file, who verifies it (`User`, `Agent`, `Validator`, or `N/A — lean mode`), and when. Agent-owned files are checked by the AI, `validate-docs.sh`, `preflight.sh`, and the consistency check; they are not signed off by the user unless the map says so. Before coding, the map must have no unexplained `Pending` rows.

Gate 1 checks the staged sign-off (`G1-11`), the consistency check (`G1-12`), the requirements checklist (`G1-13`), execution readiness (`G1-14`, recorded in §2.5 after the pre-execution checklist is complete and confirmed), and web launch requirements (`G1-15`, or `N/A — no web UI`). Gate 2 checks the deployment sign-off (`VR-10`), the converge verdict (`VR-11`), the memory audit (`VR-12`), and for web UIs the web launch checklist (`WR-01`).

## Scope guard and project memory

- **Scope guard** (`references/scope-guard.md`): the agent-facing contract in `docs/00-index.md` §1.1 lists in/out scope, non-goals, allowed paths, read-only areas, forbidden actions, approved dependencies, and data boundaries. Out-of-scope work stops the phase and becomes a `CR-xx` change request that needs user approval before documents, phase file, and memory are updated.
- **Execution readiness** (`references/checklists/pre-execution.md`): 28 agent-owned, user-confirmed checks across scope, documents/gates, phase readiness, environment/secrets, and evidence/stop conditions — the blocking checklist behind `G1-14`.
- **Web launch readiness** (`references/checklists/web-launch.md`): 20 evidence-based checks (`WL-01`–`WL-20`) across real-device UX, page goals/specific CTAs, contact placement, working links, helpful 404, contrast, real social proof, forms and confirmation, privacy policy page, titles/meta descriptions/Open Graph/favicon/alt text, `robots.txt`/noindex, sitemap submission, analytics events, and cross-device/cross-browser testing — the conditional gate behind `WR-01` (Gate 2) and `PD-09` (Gate 3).
- **Project memory** (`references/memory-protocol.md`): `docs/agents/14-project-memory.md` is layered into invariants, ADRs, lessons learned, glossary, constraints/assumptions with expiry, open questions/risks, known issues, session handoffs, environment notes, archive, and a health check. Append-only, evidence-linked, no secrets or PII.

## Security built in

- **Backup 3-2-1-1-0**: 3 copies, 2 media types, 1 offsite, 1 immutable/offline, **0 restore errors**
- Production and backup access separated (different credentials, roles, accounts)
- MFA/2FA enforced for privileged accounts, cloud, repos, and backups
- Service accounts separated from user accounts, least privilege, rotatable
- `.env` never committed; secret manager + `.env.example` + secret scanning in CI
- Database normalized to 3NF/BCNF with documented exceptions
- Pre-deploy gate: **reduce attack surface**, **harden access**, **visibility & recovery**

## Optional skill integrations

During discovery (Round 4, after the tech stack and before delivery), the skill asks with interactive choices whether to install and use two third-party skills:

| Skill | Repository | Used for |
|---|---|---|
| UI/UX Pro Max | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Design system and UI/UX specification (`09-uiux-spec.md`), UI phases |
| Security Audit | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | Threat model draft, diff review, pre-deploy audit evidence (Gate 2) |

For each one you can choose **Yes, install & use (Recommended)**, **Yes, already installed**, or **No, skip**. When screen designs or a design system/brand already exist, `No, skip` is recommended for UI/UX Pro Max so it cannot replace the existing visual design. Nothing is installed without your explicit "yes". Details and install commands are in [`references/integrations.md`](references/integrations.md).

## Portable interactive questions

Discovery and clarify use whichever structured question tool the harness exposes, authored to one portable contract (`references/question-tools.md`) so the same question bank works everywhere:

| Harness | Question tool | Multi-select flag |
|---|---|---|
| OpenCode | `question` | `multiple` |
| Claude Code | `AskUserQuestion` | `multiSelect` |
| Codex CLI / IDE | `request_user_input` | — (plain-text checklist; tool may be gated by plan mode) |
| Cursor | `AskQuestion` | `allow_multiple` / `allowMultiple` |
| GitHub Copilot (VS Code) | `askQuestions` / `vscode_askQuestions` | `multiSelect` |
| Gemini CLI | `ask_user` | `multiSelect` |
| Antigravity | `ask_question` | `is_multi_select` |
| Cline / Roo / Kilo | `ask_followup_question` | — (one question per call) |
| Any harness without a question tool | numbered plain-text list | plain-text checklist |

The canonical limits follow the strictest harness: **at most 3 questions per call**, header ≤12 characters (where the tool has one), 2–3 options (2–4 for multi-select), 1–5 word labels, recommended option first, and a separate one-line description. Questions use the language of the first message, then the Q0.2 output language once answered. Free text stays available through the tool's own "Other" field or fallback; never add a manual `Other` option where the UI already adds one. If a tool is missing, disabled, fails validation, or auto-skips without real user input, the same batch is re-asked as a numbered plain-text list — auto-generated answers are never recorded. `tests/check-question-bank.pl` enforces the limits on `references/discovery.md` in CI.

## Install

### OpenCode

Global (available in every project):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.config/opencode/skills/project-blueprint
```

Project-local:

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  .opencode/skills/project-blueprint
```

You can also keep the repo anywhere and register it in `opencode.jsonc`:

```jsonc
{
  "skills": ["~/path/to/project-blueprint"]
}
```

### Slash command (`/project-blueprint`)

The repo ships `commands/project-blueprint.md`. Copy it into your commands directory, then run `/project-blueprint <your request>`; the command loads this skill and forwards your request as `$ARGUMENTS`.

OpenCode global (after installing the skill globally):

```sh
mkdir -p ~/.config/opencode/commands
cp ~/.config/opencode/skills/project-blueprint/commands/project-blueprint.md \
  ~/.config/opencode/commands/
```

OpenCode project-local: copy `commands/project-blueprint.md` into `.opencode/commands/`. Claude Code global or project-local: copy the same file into `~/.claude/commands/` or `.claude/commands/`. Other harnesses can paste the command body into their custom prompt or use natural language instead.

### Claude Code

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

### Other harnesses

Copy this folder into the harness skills directory (any harness that supports `SKILL.md` with YAML frontmatter):

| Harness | Global skills directory |
|---|---|
| Codex | `~/.agents/skills/` |
| Cursor | `~/.cursor/skills/` or `~/.agents/skills/` |
| GitHub Copilot | `~/.copilot/skills/` or `~/.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` or `~/.agents/skills/` |
| Antigravity | `~/.gemini/config/skills/` (or `.agents/skills/` in the workspace) |

No runtime dependencies beyond `bash` and `perl` for the scaffold and validator scripts, plus `git` for the tracked-secrets check.

### Check your installation

Run the doctor to verify the skill files, templates, commands, and required tools:

```sh
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh
# or point it at a generated project:
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh /path/to/project
```

It ends with `Result: OK`. Any missing file, tool, or project check prints `FAIL:` with the reason and exit code 1.

## Usage

Trigger the skill in natural language, for example:

- "Mulai proyek baru: aplikasi manajemen inventaris untuk UMKM."
- "Mulai proyek kecil pakai mode lean: aplikasi catatan penjualan."
- "Desain di Figma sudah ada — buatkan dokumen dan rencana build-nya."
- "Dokumentasikan repo yang sudah ada ini dan rencanakan fase berikutnya."
- "Buatkan PRD, ERD, dan arsitektur untuk project ini."
- "Pecah development jadi fase dan mulai fase 1."
- "Verifikasi kesiapan deploy aplikasi ini."

For manual scaffolding, set `SKILL_DIR` to the folder containing this skill’s `SKILL.md` and `PROJECT_DIR` to the target project directory. Choose one mode.

```sh
bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My Project" --mode full
# For Lean, use --mode lean on the first run.
```

### Command cheat sheet

Set these once; the scaffold prints both paths.

```sh
SKILL_DIR="$HOME/.config/opencode/skills/project-blueprint"
PROJECT_DIR="$HOME/projects/my-app"
STAGE=1
PHASE=phase-01-setup.md
```

| Task | Command |
|---|---|
| Check the installation or a project | `bash "$SKILL_DIR/scripts/doctor.sh" "$PROJECT_DIR"` |
| Scaffold a project | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My Project" --mode full` |
| Scaffold a small project | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My Project" --mode lean` |
| Validate the current stage | `bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"` |
| List assumptions and open questions | `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` |
| Prepare execution readiness | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare` |
| Final readiness check before coding | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` |
| Closeout check after every phase is Done | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| Check what a template upgrade would change | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run` |
| Refresh templates and write `*.blueprint-new` for edited files | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"` |
| Trace requirements → tasks → tests → evidence | `bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict` |

## Glossary

[references/glossary.md](references/glossary.md) maps every document, agent role, marker, gate, ID, and status value to plain language. Most-used codes:

| Code | Meaning |
|---|---|
| `G1-11` / `G1-12` / `G1-13` | Staged sign-off complete / consistency check clean / requirements checklist reviewed |
| `G1-14` / `G1-15` | Execution readiness confirmed / web launch requirements documented |
| `VR-10` / `VR-11` / `VR-12` | Deployment sign-off / final converge / memory audit (Gate 2) |
| `WR-01` / `PD-09` | Web launch checklist complete / live web re-check after deploy |
| `PRE-xxx` / `CHK-xxx` / `WL-xx` | Pre-execution check / requirements-quality check / web launch check |
| `CR-xx` / `CT-xx` / `SH-xx` | Change request / convergence task / session handoff |
| `[NEEDS CLARIFICATION]` / `[ASSUMPTION]` | Critical unknown to ask / default for the user to confirm |

## Troubleshooting

| Symptom | What to do |
|---|---|
| Questions appear as a numbered text list instead of selectable cards | Your harness has no structured question tool or the call failed; the fallback is expected. Reply with letters, labels, or your own answer |
| `default` did not answer the output language or an integration | Those questions have no default by design; answer them explicitly |
| Existing `README.md`, `AGENTS.md`, or docs were left untouched by the scaffold | Existing files are preserved on purpose. Use `FORCE=1` only with explicit approval when you truly want to overwrite them |
| A fresh scaffold fails `validate-docs.sh` on placeholders | Expected: templates contain `[Fill: ...]` markers until the AI fills them |
| `preflight.sh` returns `NOT READY` | Read the first `ERROR:` line, fix that record, and rerun. It never replaces user confirmation |
| `preflight.sh` says the active phase status is `Done` after the last phase | Run the closeout check: `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| `validate-docs.sh` warns `not a git repository` | Initialize Git in the project (`git init`) so tracked-secret checks and CI work |
| `doctor.sh` reports a missing file or tool | Re-clone the skill and install the missing requirement (`bash`, `perl`, or `git`) |
| I chose the wrong output language | Tell the AI explicitly; it updates `Output language` in `docs/00-index.md` and continues in the new language |
| I want fewer documents | Pick Lean mode in Round 0 or pass `--mode lean`. Upgrading later is a `CR-xx` change request |
| `upgrade.sh` writes `*.blueprint-new` files | Those files were edited after scaffolding or come from an older scaffold without `.project-blueprint.json`; the originals were left untouched. Merge the new template by hand, then delete the `.blueprint-new` copy |
| `trace-report.sh --strict` fails on warnings | Add the missing trace (task tag, test case, BR → FR link) or run without `--strict` to see warnings only. NFR rows marked `N/A` are reported as `N/A` |

## Repo structure

```text
project-blueprint/
├── SKILL.md
├── QUICKSTART.md
├── QUICKSTART.id.md
├── commands/
│   └── project-blueprint.md
├── README.md
├── README.id.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── LICENSE
├── VERSION
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── pages.yml
├── scripts/
│   ├── lib/
│   │   ├── BlueprintManifest.pm
│   │   ├── BlueprintScan.pm
│   │   ├── scan_docs.pl
│   │   ├── preflight_checks.pl
│   │   ├── upgrade_project.pl
│   │   └── trace_report.pl
│   ├── scaffold.sh
│   ├── upgrade.sh
│   ├── doctor.sh
│   ├── validate-docs.sh
│   ├── review-digest.sh
│   ├── trace-report.sh
│   └── preflight.sh
├── examples/
│   ├── README.md
│   └── link-checker/
├── site/
│   ├── index.html
│   ├── id/index.html
│   ├── assets/
│   ├── robots.txt
│   ├── sitemap.xml
│   └── llms.txt
├── tests/
│   ├── smoke.sh
│   ├── regression.pl
│   ├── check-question-bank.pl
│   └── check-site.pl
└── references/
    ├── glossary.md
    ├── discovery.md
    ├── question-tools.md
    ├── clarify.md
    ├── consistency-check.md
    ├── converge.md
    ├── scope-guard.md
    ├── memory-protocol.md
    ├── security-baseline.md
    ├── security-gates.md
    ├── phase-planning.md
    ├── integrations.md
    ├── checklists/
    │   ├── requirements.md
    │   ├── pre-execution.md
    │   └── web-launch.md
    ├── vibe-coding/
    │   ├── README.md
    │   └── 00-project-rules.md ... 20-roadmap.md
    ├── scaffold/
    │   ├── AGENTS.md
    │   ├── README.md
    │   ├── agents-readme-lean.md
    │   ├── .env.example
    │   └── gitignore
    └── document-templates/
        ├── 00-index.md
        └── 01-brd.md ... 14-drp.md
```

## Development

```sh
# Syntax check
for file in scripts/*.sh tests/*.sh; do bash -n "$file" || exit 1; done
for file in scripts/lib/*.pm scripts/lib/*.pl tests/*.pl; do perl -Iscripts/lib -c "$file" || exit 1; done

# Smoke tests (scaffold + validator + review digest + preflight + question bank + landing site, needs bash, perl, git)
bash tests/smoke.sh

# Question bank limits only
perl tests/check-question-bank.pl references/discovery.md

# Landing site SEO and static asset checks only
perl tests/check-site.pl site

# Markdown lint (optional locally, enforced in CI)
npx --yes markdownlint-cli2@0.24.2 "**/*.md" "#node_modules"
```

See [`CONTRIBUTING.md`](CONTRIBUTING.md) for contribution rules and [`CHANGELOG.md`](CHANGELOG.md) for release history.

The landing site in [`site/`](site/) deploys to GitHub Pages through `.github/workflows/pages.yml`; the same static checks run in CI.

## Requirements

- `bash`
- `perl` (preinstalled on macOS and most Linux distributions)
- `git` for the tracked-secrets check in `validate-docs.sh`

## Support

Project Blueprint is free and MIT-licensed, and it keeps getting better as I keep learning. If it helped you plan something real — or you just want to cheer on the next release — you can support me on Sociabuzz. Every bit goes back into leveling up and shipping better tools.

[Support on Sociabuzz ↗](https://sociabuzz.com/devankaptra/tribe)

## License

MIT — see [LICENSE](LICENSE).
