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
9. **Optional integrations are opt-in**: ask via the interactive question tool (or its plain-text fallback) in discovery Round 4, following `references/question-tools.md`, install third-party skills (`ui-ux-pro-max`, `security-audit`) only on an explicit "yes", and never modify third-party skill files.
10. **User verifies before coding**: after the documents are filled (and the phase plan is ready), present the mandatory verification list in `docs/00-index.md` §2 and wait for the user's explicit sign-off. Never start Phase 4 without it.
11. **No silent guessing**: while filling documents, mark critical unknowns (auth, sensitive data, money, compliance, retention, backup/DR) with `[NEEDS CLARIFICATION: <question>]` and non-critical defaults with `[ASSUMPTION: <statement>]`. Resolve clarifications before user sign-off; never guess a critical requirement.
12. **Scope guard**: the agent-facing scope contract lives in `docs/00-index.md` §1.1 (allowed paths, forbidden actions, approved dependencies). No code outside the approved scope; out-of-scope work becomes a `CR-xx` change request that needs user approval. See `references/scope-guard.md`.
13. **Execution readiness**: no Phase 4 work until `docs/checklists/pre-execution.md` is complete with evidence, the active phase passes the Definition of Ready, the preflight passes, and the user confirms `G1-14`. A checklist is not a substitute for user sign-off.
14. **Project memory**: read `docs/agents/14-project-memory.md` at the start of every session/phase and write a session handoff before ending one. Append-only, evidence-linked, no secrets or PII. See `references/memory-protocol.md`.
15. **Web launch readiness (projects with a web UI)**: define page goals/CTAs, contact, forms, privacy policy, SEO/share metadata, analytics, and compatibility requirements in the docs (`G1-15`), then pass `docs/checklists/web-launch.md` (`WL-01`–`WL-20`) with evidence before deploy (`WR-01`) and re-check live items after deploy (`PD-09`). Failing applicable items block deployment. Projects without a web UI record `N/A — no web UI`. See `references/checklists/web-launch.md`.

## Workflow

### Phase 0 — Discovery

Ask, do not assume. Use the question bank and option lists in `references/discovery.md`.

**How to ask**: use the harness's structured question tool when available (OpenCode `question`, Claude Code `AskUserQuestion`, Codex `request_user_input`, Antigravity `ask_question`, Gemini CLI `ask_user`, GitHub Copilot `askQuestions`, Cursor `AskQuestion`, or another multiple-choice prompt) so questions appear as selectable options with a free-text answer always available. Follow the portable contract in `references/question-tools.md`: at most 3 questions per call, header ≤12 characters, 2–3 options (2–4 for multi-select), recommended option first. `references/discovery.md` already splits the rounds into batches of at most 3 questions (Rounds 1A–5D; Rounds 5C–5D cover web visibility, conversion, contact, and analytics and are asked only for projects with a web UI), translated into the user's language; wait for each batch before sending the next. If the tool is missing, disabled, fails, or returns an auto-skipped answer, ask the same batch as a plain-text numbered list. Tell the user once at the start, in their language, that they can reply `default` for the recommended options in the current round or `default for the rest` for all remaining rounds (for Indonesian: `default` / `default untuk sisanya`; `rekomendasi` is also accepted); questions without a recommended option (for example sensitive data, compliance, timeline, or deploy target) still need an explicit answer.

In Round 4 (after the tech stack rounds, before delivery), ask in one call (2 questions) whether to install and use the optional `ui-ux-pro-max` (only if the project has a UI) and `security-audit` skills — see `references/integrations.md`. Install only when the user agrees, then record the choices in the "Integrations" table of `docs/00-index.md`.

Confirm: business goals, users, features, sensitive data, scale, timeline, deploy target, compliance, integrations, **tech stack** (frontend, backend, database, hosting, CI/CD, auth), and for web UIs the web visibility, primary conversion goal, contact channel, and analytics choice.

Do not scaffold until the user answers or explicitly accepts proposed defaults. Record the answers in the "Project brief" section of `docs/00-index.md`.

### Phase 1 — Scaffold

Run the scaffold script from the skill base directory (the base directory is provided when this skill loads):

```sh
bash <skill-base-dir>/scripts/scaffold.sh <project-dir> "<Project Name>"
```

This creates `docs/` with 15 templates, `docs/agents/` with the vibe coding pack, `docs/checklists/requirements.md`, `docs/checklists/pre-execution.md`, `docs/checklists/web-launch.md`, `README.md`, `AGENTS.md`, `.env.example`, and `.gitignore`.

**Language**: write documents in the user's working language. Template headings are canonical English; translate headings when writing in another language. Keep document codes (BRD, PRD, ...) and filenames unchanged.

### Phase 2 — Fill documents

Complete every template in `references/document-templates/` inside the project's `docs/` folder, in order: `00-index` → `01-brd` → ... → `14-drp`.

Then complete the vibe coding pack in `docs/agents/` using `references/vibe-coding/`, in reading order: `00-project-rules` → `15-workflow` → `01-system-overview` → `20-roadmap` → role docs `03`–`12` → standards `16`–`18` → `14-project-memory`.

Rules:

- Never silently guess a critical requirement. Use the markers from `references/clarify.md`: `[Fill: ...]` (template placeholder to replace), `[NEEDS CLARIFICATION: <question>]` (critical unknown — ask the user, do not guess), `[ASSUMPTION: <statement>]` (non-critical default for the user to confirm).
- No `[Fill: ...]` placeholders left behind when Phase 2 is done.
- Cross-reference related documents and keep IDs consistent (`BR-01`, `FR-01`, `TC-01`, ...).
- DDD must include the ERD (Mermaid) and the normalization rationale.
- SAD must map the 3-2-1-1-0 backup architecture.
- DRP must include a step-by-step restore procedure and a test schedule.
- Security requirements belong in SRS and SAD, not only in the gate checklist.
- The 14 project documents remain the canonical source. `docs/agents/02-architecture.md` and `docs/agents/19-deployment.md` are indexes/pointers to the canonical docs — do not duplicate their content.
- Keep `docs/agents/` consistent with the project docs and fill its status tracker.
- Fill `docs/00-index.md` §1.1 scope boundaries from the BRD/PRD and the discovery answers, and create the initial entries in `docs/agents/14-project-memory.md` (project invariants, first ADRs, glossary, constraints, initial handoff) following `references/memory-protocol.md`.
- If `ui-ux-pro-max` is enabled, load it and use its design-system and UX guidance to fill `09-uiux-spec.md` (record tokens/styles and link any persisted `design-system/` files). If it is not enabled, fill the template from the project brief only.
- For web UIs, fill `09-uiux-spec.md` §4–§6 and §10–§15 (page goals/CTAs, contact and trust proof, forms and confirmation, contrast, mobile real-device rules, SEO/share metadata, analytics), `02-prd.md` §10 (conversion goal, contact channels, social proof sources), `03-srs.md` NFR-13–NFR-16, `11-test-plan.md` §9 (compatibility matrix and web launch tests), and `12-deployment-plan.md` §10 from the discovery answers. Otherwise record `N/A — no web UI`.

### Phase 2.5 — Clarify and consistency check

Run both before asking the user to verify anything:

1. **Clarify** — follow `references/clarify.md`. Scan the filled documents for ambiguity, ask at most 5 high-impact questions (in batches of at most 3, using the portable protocol in `references/question-tools.md`), write the answers back into the documents, and resolve every critical `[NEEDS CLARIFICATION]` marker. Waived items are rewritten as `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4.
2. **Consistency check** — follow `references/consistency-check.md` and run the deterministic validator first:

   ```sh
   bash <skill-base-dir>/scripts/validate-docs.sh <project-dir>
   ```

   Fix CRITICAL/HIGH findings (with user approval) and rerun until the validator reports no `ERROR` and the report has zero open CRITICAL/HIGH findings. Record the report path as Gate 1 evidence (`G1-12`).
3. Ask the user to review the reviewer-owned checklist `docs/checklists/requirements.md` (`G1-13`). The AI must never tick reviewer checkboxes.

### Phase 3 — Phase plan

Follow `references/phase-planning.md`. Create `docs/phases/phase-NN-<name>.md` files, each with scope, tasks, acceptance criteria, security checks, and dependencies. Use the traceable task format (`T-001 [P] [FR-xx] [path] ...`), tests first, checkpoints per group, and MVP (P1) slices first. Fill the trackers in `docs/00-index.md` and `docs/agents/20-roadmap.md`; the roadmap and phase files must agree.

#### User verification (blocking before coding)

When the documents and phase plan are ready, stop and ask the user to read and verify the mandatory list in `docs/00-index.md` §2:

- Before coding: `01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, the core agent pack (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`), and the requirements-quality checklist `docs/checklists/requirements.md`.
- Before the related stage: `09-uiux-spec.md` (before UI phases), `11-test-plan.md` (before QA), `12-deployment-plan.md` (before deployment / Gate 2), and `docs/checklists/web-launch.md` (before deployment for projects with a web UI; `N/A — no web UI` otherwise).

Confirm the consistency check is clean first. Present the list with a one-line reason per document, wait for the user's explicit confirmation, and record the sign-off in `docs/00-index.md` §2.3 (waivers and resolved clarifications in §2.4). If the user requests changes, update the documents, rerun clarify/consistency checks, and re-confirm. Do not start Phase 4 until the pre-coding documents are marked verified and Gate 1 passes.

Then complete execution readiness:

1. Fill `docs/checklists/pre-execution.md` with evidence for the active phase (mark `N/A` with a reason only when an item truly does not apply).
2. Confirm the phase passes the Definition of Ready in `references/phase-planning.md` (dependencies, tests-first plan, test baseline, rollback, memory read).
3. Run `bash <skill-base-dir>/scripts/preflight.sh <project-dir>` and fix every `ERROR`.
4. Ask the user to confirm the completed checklist and record it in `docs/00-index.md` §2.5 (`G1-14`).

### Phase 4 — Sequential execution

- Before dispatching the first task: run the preflight, read `docs/agents/14-project-memory.md` (last handoff, open questions, relevant ADRs), and confirm the active phase's Definition of Ready.
- Execute exactly one phase per iteration, following the agent roles in `docs/agents/03-orchestrator.md` and the loop in `docs/agents/15-workflow.md`.
- Start only when the previous phase is Done, the plan's acceptance criteria pass, the user verification checklist in `docs/00-index.md` §2.1 is marked verified, and `G1-14` is confirmed.
- Enforce the scope contract (`docs/00-index.md` §1.1). Stop out-of-scope work, record a `CR-xx`, and ask the user.
- If `ui-ux-pro-max` is enabled, load it for UI phases. If `security-audit` is enabled, use its diff review mode for changes when practical.
- Before marking a phase Done, run the converge check in `references/converge.md`: assess code, tests, and docs against the phase's intent, append remaining gaps to the phase file as `CT-xx` tasks (append-only), and re-check until the verdict is `Converged` or the user explicitly accepts the remaining items in writing.
- After each phase: run tests, update `docs/checklists/web-launch.md` evidence for touched web pages (or `N/A — no web UI`), record evidence, update `docs/00-index.md` and `docs/agents/14-project-memory.md` (decisions, lessons, session handoff), summarize the result, and ask to proceed.

### Phase 5 — Pre-deploy gate

Run Gate 2 in `references/security-gates.md`: reduce attack surface, harden access, visibility & recovery, plus the 3-2-1-1-0 backup design, MFA, account separation, secret scanning, the final converge verdict across all phases (`VR-11`), and the memory audit (`VR-12`).

For projects with a web UI, complete `docs/checklists/web-launch.md` (`WL-01`–`WL-20`: real-phone check, page goals and specific CTAs, working links, helpful 404, contrast, real social proof, forms and confirmation, privacy policy, unique titles/meta/OG/favicon/alt text, robots.txt/noindex, sitemap, analytics, cross-browser testing) and record the summary and `WR-01` in `docs/12-deployment-plan.md` §10. Any failing applicable item blocks deployment. Projects without a web UI record `N/A — no web UI`.

If `security-audit` is enabled, run its audit workflow and attach the report as Gate 2 evidence (fix or explicitly accept critical/high findings). If it cannot run, say so and fall back to the built-in checklist.

Any failing item blocks deployment.

### Phase 6 — Post-deploy gate

Run Gate 3: restore drill with 0 errors, monitoring and alerting verified, runbook and DRP updated with real values, backup access confirmed separate. For web UIs, re-check live web items (`PD-09`: titles/meta/OG/favicon, robots.txt and sitemap, analytics traffic and conversion events, real-device smoke on key pages) and record the result in `docs/12-deployment-plan.md` §10. Record the deploy result, restore evidence, and remaining risks in project memory.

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
    ├── checklists/
    │   ├── requirements.md
    │   ├── pre-execution.md
    │   └── web-launch.md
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
| `references/discovery.md` | Question bank for Phase 0 (batches of at most 3 questions) |
| `references/question-tools.md` | Portable question protocol: harness matrix, limits, field mapping, plain-text fallback, recovery rules |
| `references/clarify.md` | Marker semantics, ambiguity scan, targeted clarify questions (Phase 2.5) |
| `references/consistency-check.md` | Read-only cross-document analysis report format and severity (Phase 2.5) |
| `references/converge.md` | Read-only docs ↔ code ↔ tests convergence check with append-only tasks (Phase 4, Gate 2) |
| `references/scope-guard.md` | Scope contract, forbidden actions, change-request protocol, scope-creep signals |
| `references/memory-protocol.md` | Read/write protocol, entry types, handoff format, compaction, memory audit |
| `references/checklists/requirements.md` | Reviewer-owned requirements-quality checklist (scaffolded to `docs/checklists/`) |
| `references/checklists/pre-execution.md` | Execution-readiness checklist before the first line of code (scaffolded to `docs/checklists/`) |
| `references/checklists/web-launch.md` | Web launch checklist `WL-01`–`WL-20` (mobile, UX, conversion, privacy, SEO, analytics, compatibility) for projects with a web UI; Gate 2 `WR-01`, Gate 3 `PD-09` |
| `references/security-baseline.md` | Security rules and architecture requirements |
| `references/security-gates.md` | Gate 1–3 checklists and evidence |
| `references/phase-planning.md` | Phase file format, task format, and tracker rules |
| `references/integrations.md` | Optional `ui-ux-pro-max` and `security-audit` integrations: consent, install, usage |
| `references/vibe-coding/` | 21 ready-to-fill agent/workflow templates for `docs/agents/` |
| `references/document-templates/` | 15 ready-to-fill document templates |
| `scripts/scaffold.sh` | Generate the project documentation scaffold |
| `scripts/validate-docs.sh` | Deterministic checks: placeholders, fences, links, diagrams, secrets hygiene |
| `scripts/preflight.sh` | Deterministic execution-readiness check before Phase 4 |

## Portability

This skill uses only Markdown instructions and small bash scripts (`scripts/scaffold.sh`, `scripts/validate-docs.sh`, `scripts/preflight.sh`) with no harness-specific tools. Interactive questions use whichever structured question tool the harness exposes, mapped to one portable contract (`references/question-tools.md`), with a numbered plain-text fallback, so it works in any harness that supports Agent Skills (`SKILL.md`).
