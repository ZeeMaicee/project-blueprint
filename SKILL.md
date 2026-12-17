---
name: Project Blueprint
description: Bootstrap a new software project with a complete documentation suite (BRD, PRD, SRS, SAD, HLD, LLD, DDD/ERD, API spec, UI/UX spec, TDD, test plan, deployment plan, operations runbook, DRP), an AGENTS.md, a vibe-coding agent pack (orchestrator, planner, architect, backend, frontend, QA, debug, security, DevOps, reporter, workflow, standards, roadmap), and a sequential phase plan with mandatory security gates (3-2-1-1-0 backups, MFA, separated service/user accounts, secrets hygiene, reduce attack surface, harden access, visibility & recovery). Use when starting a new project or repository, generating project documentation, planning development phases, setting up agent workflows for vibe coding, or verifying deploy readiness. Gunakan juga saat memulai proyek baru, membuat PRD/ERD/arsitektur, atau menyiapkan inisialisasi proyek.
---

# Project Blueprint

Turn a project idea into a documented, secure, sequentially executable plan before code is written.

## When to use

- Starting a new project or repository (web app, API, mobile, CLI, data).
- The user asks for BRD, PRD, SRS, SAD, HLD, LLD, DDD, ERD, API spec, UI/UX spec, TDD, test plan, deployment plan, operations runbook, or DRP.
- The user asks to break development into phases or to execute a phase plan.
- The user asks to verify deploy readiness or the security posture of a project.

Full mode is the default. If the user explicitly asks for a subset, generate only those documents and mark the rest as N/A in `docs/00-index.md`.

## Hard rules (never bypass)

1. **Backup 3-2-1-1-0**: at least 3 copies of data, 2 different media types, 1 offsite, 1 immutable or offline, and **0 errors** in the latest restore test.
2. **Separate access**: production and backup must use different credentials, roles, and accounts. One key must never control both.
3. **MFA everywhere**: privileged accounts, cloud consoles, repository hosting, and backup systems require MFA/2FA.
4. **Accounts**: service accounts are non-human, least-privilege, and rotatable. User accounts are separate. No shared logins.
5. **Secrets**: `.env` and secrets never enter git. Use a secret manager, keep `.env.example`, and run secret scanning in CI.
6. **Database**: normalize to 3NF minimum (BCNF where practical). Any denormalization must be documented with a reason.
7. **Security gates**: no deploy until Gate 2 in `references/security-gates.md` passes. No "done" until Gate 3 passes.
8. **Sequential phases**: execute one phase at a time, verify it, update the tracker, then continue.
9. **Optional integrations are opt-in**: ask via the interactive question tool in discovery Round 4, install third-party skills (`ui-ux-pro-max`, `security-audit`) only on an explicit "yes", and never modify third-party skill files.
10. **User verifies before coding**: after the documents are filled (and the phase plan is ready), present the mandatory verification list in `docs/00-index.md` §2 and wait for the user's explicit sign-off. Never start Phase 4 without it.

## Workflow

### Phase 0 — Discovery

Ask, do not assume. Use the question bank and option lists in `references/discovery.md`.

**How to ask**: if the harness has a structured multiple-choice question tool (OpenCode: `question`; Claude Code: `AskUserQuestion`), use it so the questions appear as selectable options in the user's input box, with a free-text/`Other` answer always available. Ask 2–5 questions per call, one round at a time, translated into the user's language. If no such tool exists, ask the same questions as a plain-text numbered list.

In Round 4 (after the tech stack round, before delivery), ask via the interactive question tool whether to install and use the optional `ui-ux-pro-max` (only if the project has a UI) and `security-audit` skills — see `references/integrations.md`. Install only when the user agrees, then record the choices in the "Integrations" table of `docs/00-index.md`.

Confirm: business goals, users, features, sensitive data, scale, timeline, deploy target, compliance, integrations, and **tech stack** (frontend, backend, database, hosting, CI/CD, auth).

Do not scaffold until the user answers or explicitly accepts proposed defaults. Record the answers in the "Project brief" section of `docs/00-index.md`.

### Phase 1 — Scaffold

Run the scaffold script from the skill base directory (the base directory is provided when this skill loads):

```sh
bash <skill-base-dir>/scripts/scaffold.sh <project-dir> "<Project Name>"
```

This creates `docs/` with 15 templates, `docs/agents/` with the vibe coding pack, `README.md`, `AGENTS.md`, `.env.example`, and `.gitignore`.

**Language**: write documents in the user's working language. Template headings are canonical English; translate headings when writing in another language. Keep document codes (BRD, PRD, ...) and filenames unchanged.

### Phase 2 — Fill documents

Complete every template in `references/document-templates/` inside the project's `docs/` folder, in order: `00-index` → `01-brd` → ... → `14-drp`.

Then complete the vibe coding pack in `docs/agents/` using `references/vibe-coding/`, in reading order: `00-project-rules` → `15-workflow` → `01-system-overview` → `20-roadmap` → role docs `03`–`12` → standards `16`–`18` → `14-project-memory`.

Rules:

- No `[Fill: ...]` placeholders left behind.
- Cross-reference related documents and keep IDs consistent (`BR-01`, `FR-01`, `TC-01`, ...).
- DDD must include the ERD (Mermaid) and the normalization rationale.
- SAD must map the 3-2-1-1-0 backup architecture.
- DRP must include a step-by-step restore procedure and a test schedule.
- Security requirements belong in SRS and SAD, not only in the gate checklist.
- The 14 project documents remain the canonical source. `docs/agents/02-architecture.md` and `docs/agents/19-deployment.md` are indexes/pointers to the canonical docs — do not duplicate their content.
- Keep `docs/agents/` consistent with the project docs and fill its status tracker.
- If `ui-ux-pro-max` is enabled, load it and use its design-system and UX guidance to fill `09-uiux-spec.md` (record tokens/styles and link any persisted `design-system/` files). If it is not enabled, fill the template from the project brief only.

#### User verification (blocking before coding)

When the documents are filled, stop and ask the user to read and verify the mandatory list in `docs/00-index.md` §2:

- Before coding: `01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, and the core agent pack (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`).
- Before the related stage: `09-uiux-spec.md` (before UI phases), `11-test-plan.md` (before QA), `12-deployment-plan.md` (before deployment / Gate 2).

Present the list with a one-line reason per document, wait for the user's explicit confirmation, and record the sign-off in `docs/00-index.md` §2.3. If the user requests changes, update the documents and re-confirm. Do not start Phase 4 until the pre-coding documents are marked verified.

### Phase 3 — Phase plan

Follow `references/phase-planning.md`. Create `docs/phases/phase-NN-<name>.md` files, each with scope, tasks, acceptance criteria, security checks, and dependencies. Fill the trackers in `docs/00-index.md` and `docs/agents/20-roadmap.md`; the roadmap and phase files must agree.

### Phase 4 — Sequential execution

- Execute exactly one phase per iteration, following the agent roles in `docs/agents/03-orchestrator.md` and the loop in `docs/agents/15-workflow.md`.
- Start only when the previous phase is Done, the plan's acceptance criteria pass, and the user verification checklist in `docs/00-index.md` §2.1 is marked verified.
- If `ui-ux-pro-max` is enabled, load it for UI phases. If `security-audit` is enabled, use its diff review mode for changes when practical.
- After each phase: run tests, record evidence, update `docs/00-index.md` and `docs/agents/14-project-memory.md`, summarize the result, and ask to proceed.

### Phase 5 — Pre-deploy gate

Run Gate 2 in `references/security-gates.md`: reduce attack surface, harden access, visibility & recovery, plus the 3-2-1-1-0 backup design, MFA, account separation, and secret scanning.

If `security-audit` is enabled, run its audit workflow and attach the report as Gate 2 evidence (fix or explicitly accept critical/high findings). If it cannot run, say so and fall back to the built-in checklist.

Any failing item blocks deployment.

### Phase 6 — Post-deploy gate

Run Gate 3: restore drill with 0 errors, monitoring and alerting verified, runbook and DRP updated with real values, backup access confirmed separate.

Record the evidence in the runbook and DRP.

## Output layout

```text
<project>/
├── README.md
├── AGENTS.md
├── .env.example
├── .gitignore
└── docs/
    ├── 00-index.md
    ├── 01-brd.md
    ├── 02-prd.md
    ├── 03-srs.md
    ├── 04-sad.md
    ├── 05-hld.md
    ├── 06-lld.md
    ├── 07-ddd.md
    ├── 08-api-spec.md
    ├── 09-uiux-spec.md
    ├── 10-tdd.md
    ├── 11-test-plan.md
    ├── 12-deployment-plan.md
    ├── 13-operations-runbook.md
    ├── 14-drp.md
    ├── agents/
    │   ├── README.md
    │   ├── 00-project-rules.md
    │   ├── 01-system-overview.md
    │   ├── 02-architecture.md
    │   ├── 03-orchestrator.md ... 12-reporter-agent.md
    │   ├── 13-agent-communication.md
    │   ├── 14-project-memory.md
    │   ├── 15-workflow.md
    │   ├── 16-repository-structure.md
    │   ├── 17-coding-standard.md
    │   ├── 18-testing-standard.md
    │   ├── 19-deployment.md
    │   └── 20-roadmap.md
    └── phases/
        ├── phase-01-....md
        └── ...
```

## References

| File | Use |
|---|---|
| `references/discovery.md` | Question bank for Phase 0 |
| `references/security-baseline.md` | Security rules and architecture requirements |
| `references/security-gates.md` | Gate 1–3 checklists and evidence |
| `references/phase-planning.md` | Phase file format and tracker rules |
| `references/integrations.md` | Optional `ui-ux-pro-max` and `security-audit` integrations: consent, install, usage |
| `references/vibe-coding/` | 21 ready-to-fill agent/workflow templates for `docs/agents/` |
| `references/document-templates/` | 15 ready-to-fill document templates |

## Portability

This skill uses only Markdown instructions and a POSIX shell script. It does not depend on harness-specific tools, so it works in any harness that supports Agent Skills (`SKILL.md`).
