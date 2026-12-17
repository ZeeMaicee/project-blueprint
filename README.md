# Project Blueprint

[![CI](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml/badge.svg)](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[Website](https://zeemaicee.github.io/project-blueprint/) | English | [Bahasa Indonesia](README.id.md)

A portable Agent Skill that turns a project idea — or an existing design, architecture, or codebase — into a documented, secure, sequentially executable plan — **before** code is written.

It generates a complete documentation suite, an `AGENTS.md` for AI agents, a scope contract, a pre-execution readiness checklist, an evidence-linked project memory, a reviewer-owned requirements checklist, and a phased execution plan with mandatory security gates. It also checks the documents for ambiguity, cross-document consistency, and docs-to-code convergence. It works for greenfield projects and brownfield projects alike: when screen designs, brand guidelines, architecture documents, or an existing repository already exist, they are recorded as source of truth and extended instead of redesigned or rebuilt. Works in OpenCode, Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, Antigravity, and any other harness that supports the `SKILL.md` format.

## What it does

| Phase | Output |
|---|---|
| 0. Discovery | Project brief, confirmed tech stack, constraints, compliance, existing assets (design, docs, code) intake |
| 1. Scaffold | `docs/` skeleton, 3 checklists, `docs/design/`, `AGENTS.md`, `.env.example`, `.gitignore` |
| 2. Documents | 14 project documents + 21-doc vibe coding agent pack, fully filled, with marker discipline (`[Fill]`, `[NEEDS CLARIFICATION]`, `[ASSUMPTION]`); scope boundaries (`00-index.md` §1.1) and initial project memory |
| 2.5. Clarify & consistency check | Up to 5 targeted clarify questions, deterministic `validate-docs.sh`, read-only consistency report, reviewer requirements checklist |
| 3. Phase plan | Numbered phase files with traceable tasks (`T-001 [P] [FR-xx] [path]`), tests-first order, checkpoints, MVP-first slices; Definition of Ready, pre-execution checklist (`G1-14`), `preflight.sh` |
| 4. Execution | One phase at a time; scope guard with `CR-xx` change requests; memory read/handoff per session; converge check appends remaining gaps as `CT-xx` tasks before a phase is Done |
| 5. Pre-deploy gate | Reduce attack surface, harden access, visibility & recovery, final converge verdict, memory audit (`VR-12`), web launch checklist for web UIs (`WR-01`) |
| 6. Post-deploy gate | Restore drill (0 errors), monitoring, runbook & DRP verified, live web re-check (`PD-09`), deploy recorded in memory |

## Existing design, docs, and code

The skill is not limited to greenfield projects. Discovery Round 1C asks explicitly what already exists — screen designs or brand assets, architecture or product documents, and an existing repository — with no recommended default, so nothing is guessed. When assets exist, the skill asks for links, exports, or paths and records them in `docs/00-index.md` (`Design source`, `Existing docs & code`).

- **Existing design or brand** — mockups, Figma, design tokens, or brand guidelines become the visual source of truth in `docs/09-uiux-spec.md` §9: their tokens, typography, components, and brand assets are extracted into §10–§14 instead of reinvented. The skill does not redesign or restyle them; contrast and accessibility problems are recorded as findings. `ui-ux-pro-max` is skipped by default so it cannot replace the existing design.
- **Existing architecture or product docs** — the current state is recorded as an as-is baseline (`docs/04-sad.md` §1.1), existing schema and API contracts feed `07-ddd.md` and `08-api-spec.md`, and new or changed parts are marked to-be.
- **Existing repository** — run the scaffold from the repository root: existing files are skipped and never overwritten (`FORCE=1` only with explicit approval). The baseline test/build result is recorded in `docs/11-test-plan.md` §1.1, existing paths are listed in the scope contract, and phases extend what already works instead of rebuilding it.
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

Three checks run before code is written and before a phase is called done:

- **Scope guard** — `references/scope-guard.md` defines the skill's own scope, the agent-facing scope contract in `docs/00-index.md` §1.1 (allowed paths, read-only areas, forbidden actions, approved dependencies), scope-creep signals, and the `CR-xx` change-request protocol.
- **Marker discipline** — `[Fill: ...]` is a placeholder to replace, `[NEEDS CLARIFICATION: <question>]` marks a critical unknown the AI must not guess, `[ASSUMPTION: <statement>]` marks a non-critical default. Waived items are rewritten as `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4.
- **Clarify** — scans the filled documents across 10 ambiguity categories and asks at most 5 high-impact questions with selectable options (in batches of at most 3), then writes the answers back.
- **Consistency check** — `scripts/validate-docs.sh` deterministically checks required files, unresolved placeholders, code fences, required Mermaid/hard-rule anchors, scope contract, execution-readiness record, checklists, memory handoff, relative Markdown links, and `.env` hygiene. The manual read-only pass checks duplication, ambiguity, underspecification, hard-rule alignment, coverage gaps, and inconsistency, with a severity report (CRITICAL → LOW).
- **Preflight** — `scripts/preflight.sh` deterministically checks execution readiness before the first line of code: validator clean, scope contract present, checklist complete and signed off, active phase has traceable tasks/AC/SC, memory handoff present. It never replaces the user's confirmation.
- **Converge** — before a phase is marked Done (and once more before Gate 2), compares code, tests, and docs with the phase intent and appends remaining gaps as `CT-xx` tasks. Existing tasks are never rewritten.
- **Project memory** — `references/memory-protocol.md` defines how agents read memory at session start, write decisions/lessons/handoffs, keep entries evidence-linked, compact/archive old entries, and audit memory before Gate 2 (`VR-12`).

```sh
# Deterministic document checks on a generated project
bash scripts/validate-docs.sh /path/to/project

# Execution-readiness check before Phase 4
bash scripts/preflight.sh /path/to/project
```

See [`references/clarify.md`](references/clarify.md), [`references/consistency-check.md`](references/consistency-check.md), [`references/scope-guard.md`](references/scope-guard.md), [`references/memory-protocol.md`](references/memory-protocol.md), [`references/converge.md`](references/converge.md), [`references/checklists/requirements.md`](references/checklists/requirements.md), [`references/checklists/pre-execution.md`](references/checklists/pre-execution.md), and [`references/checklists/web-launch.md`](references/checklists/web-launch.md).

## User verification before coding

The generated project includes a verification checklist in `docs/00-index.md` §2 (also echoed in `README.md`, `AGENTS.md`, and a banner on each key document), plus the reviewer-owned checklist `docs/checklists/requirements.md`. The AI must stop and ask the user to read and sign off before writing code.

| When | Documents the user must verify |
|---|---|
| Before coding (mandatory) | `01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, `agents/00-project-rules.md`, `agents/15-workflow.md`, `agents/20-roadmap.md`, and the checklist `docs/checklists/requirements.md` |
| Before UI phases | `09-uiux-spec.md` (including existing design sources in §9) |
| Before QA | `11-test-plan.md` |
| Before deploy (Gate 2) | `12-deployment-plan.md` and, for projects with a web UI, `docs/checklists/web-launch.md` (`WR-01`) |

Sign-off is recorded in `docs/00-index.md` §2.3; waivers are recorded in §2.4. If the user requests changes, the documents are updated, re-checked, and re-confirmed. Gate 1 checks this sign-off (`G1-11`), the consistency check (`G1-12`), the requirements checklist (`G1-13`), execution readiness (`G1-14`, recorded in §2.5 after the pre-execution checklist is complete and confirmed), and web launch requirements (`G1-15`, or `N/A — no web UI`). Gate 2 checks the deployment sign-off (`VR-10`), the converge verdict (`VR-11`), the memory audit (`VR-12`), and for web UIs the web launch checklist (`WR-01`).

## Scope guard and project memory

- **Scope guard** (`references/scope-guard.md`): the agent-facing contract in `docs/00-index.md` §1.1 lists in/out scope, non-goals, allowed paths, read-only areas, forbidden actions, approved dependencies, and data boundaries. Out-of-scope work stops the phase and becomes a `CR-xx` change request that needs user approval before documents, phase file, and memory are updated.
- **Execution readiness** (`references/checklists/pre-execution.md`): 20 agent-owned, user-confirmed checks across scope, documents/gates, phase readiness, environment/secrets, and evidence/stop conditions — the blocking checklist behind `G1-14`.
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
| GitHub Copilot (VS Code) | `askQuestions` / `ask_user` | `multiSelect` |
| Gemini CLI | `ask_user` | `multiSelect` |
| Antigravity | `ask_question` | `is_multi_select` |
| Cline / Roo / Kilo | `ask_followup_question` | — (one question per call) |
| Any harness without a question tool | numbered plain-text list | plain-text checklist |

The canonical limits follow the strictest harness: **at most 3 questions per call**, header ≤12 characters (where the tool has one), 2–3 options (2–4 for multi-select), 1–5 word labels, recommended option first, and a separate one-line description. Questions are always asked in the user's language. Free text stays available through the tool's own "Other" field or fallback; never add a manual `Other` option where the UI already adds one. If a tool is missing, disabled, fails validation, or auto-skips without real user input, the same batch is re-asked as a numbered plain-text list — auto-generated answers are never recorded. `tests/check-question-bank.pl` enforces the limits on `references/discovery.md` in CI.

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

### Claude Code

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

### Other harnesses

Copy this folder into the harness skills directory (any harness that supports `SKILL.md` with YAML frontmatter):

| Harness | Global skills directory |
|---|---|
| Codex | `~/.codex/skills/` |
| Cursor | `~/.cursor/skills/` or `~/.agents/skills/` |
| GitHub Copilot | `~/.copilot/skills/` or `~/.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` or `~/.agents/skills/` |
| Antigravity | `~/.gemini/config/skills/` (or `.agents/skills/` in the workspace) |

No runtime dependencies beyond `bash` and `perl` for the scaffold and validator scripts.

## Usage

Trigger the skill in natural language, for example:

- "Mulai proyek baru: aplikasi manajemen inventaris untuk UMKM."
- "Desain di Figma sudah ada — buatkan dokumen dan rencana build-nya."
- "Dokumentasikan repo yang sudah ada ini dan rencanakan fase berikutnya."
- "Buatkan PRD, ERD, dan arsitektur untuk project ini."
- "Pecah development jadi fase dan mulai fase 1."
- "Verifikasi kesiapan deploy aplikasi ini."

Or run the scaffold manually:

```sh
bash scripts/scaffold.sh /path/to/project "My Project"
```

## Repo structure

```text
project-blueprint/
├── SKILL.md
├── README.md
├── README.id.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── LICENSE
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── pages.yml
├── scripts/
│   ├── scaffold.sh
│   ├── validate-docs.sh
│   └── preflight.sh
├── site/
│   ├── index.html
│   ├── id/index.html
│   ├── assets/
│   ├── robots.txt
│   ├── sitemap.xml
│   └── llms.txt
├── tests/
│   ├── smoke.sh
│   ├── check-question-bank.pl
│   └── check-site.pl
└── references/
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
    │   ├── .env.example
    │   └── gitignore
    └── document-templates/
        ├── 00-index.md
        └── 01-brd.md ... 14-drp.md
```

## Development

```sh
# Syntax check
bash -n scripts/scaffold.sh scripts/validate-docs.sh scripts/preflight.sh tests/smoke.sh
perl -c tests/check-question-bank.pl
perl -c tests/check-site.pl

# Smoke tests (scaffold + validator + preflight + question bank + landing site, needs bash, perl, git)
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

## License

MIT — see [LICENSE](LICENSE).
