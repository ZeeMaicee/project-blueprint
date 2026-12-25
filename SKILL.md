---
name: project-blueprint
description: Plan a new software project or extend an existing repository from code, designs or architecture documents. Use for staged project documentation (BRD, PRD, SRS, SAD, DDD/ERD, test and deployment plans), AGENTS.md, an agent pack, sequential phase planning, security checks, execution readiness and deployment review. Gunakan untuk merancang proyek baru, mengembangkan repo yang sudah ada, membuat dokumen arsitektur, atau memeriksa kesiapan implementasi dan deployment.
---

# Project Blueprint

Turn a project idea into a documented, secure, sequentially executable plan before code is written.

> **Slash command:** when installed with the bundled `commands/project-blueprint.md`, run `/project-blueprint <request>` in OpenCode (or Claude Code) to load this skill and start the workflow below. The skill and the command are plain Markdown; no extra runtime is required.

## Start here

Follow the phases in order; never skip a gate. Each phase ends at a user checkpoint, so the user always knows what to review next.

1. **Orient the user.** Tell them once, in the language of their first message, what will happen (discovery → staged documents → execution readiness → phases → deploy gates) and that they can reply `default` or `default for the rest` (Indonesian: `default` / `default untuk sisanya`) outside Round 4 and Q0.2. Use `references/glossary.md` to explain IDs, gates, modes, and statuses in plain language the first time they appear.
2. **Route the request.** Use the table below to pick the entry point. If the project already has `docs/00-index.md`, read `docs/00-index.md` and the last handoff in `docs/agents/14-project-memory.md` before acting.
3. **Run one phase at a time.** Stop at every user checkpoint: stage approvals (§2.3), decisions to confirm (§2.4), execution readiness (`G1-14`), and each phase result. Never write code before all four stages are Approved, `G1-14` is confirmed, and `preflight.sh` returns `READY`.
4. **Close every checkpoint clearly.** Summarize what changed, list open decisions or findings, and state the one concrete next action the user must take or approve.

| User request | Start at | First action |
|---|---|---|
| New project or idea | Phase 0 | Ask Round 0 (mode + output language), then the discovery rounds |
| Existing design, documents, architecture, or repository | Phase 0 with Round 1C | Collect links/paths, record them as source of truth, read before asking questions they already answer |
| Specific documents only (for example PRD, ERD) | Phase 0, then the matching stage | Run discovery first, then fill only applicable documents in stage order |
| Continue an existing blueprint | The next pending checkpoint | Read `00-index.md`, checklists, and project memory; name the next unfinished stage or gate |
| Break work into phases or start coding | Phase 3 → Phase 4 | Verify Stages 1–4 Approved and execution readiness; then plan or execute one phase |
| Review deploy or security readiness | Phase 5 → Phase 6 | Full consistency check, Gate 2 (and web launch checks for web UIs), then post-deploy Gate 3 evidence |

## When to use

- Starting a new project or repository, or extending an existing one (web app, API, mobile, CLI, data).
- The project already has a screen design, mockup, design system, brand guideline, architecture documents, or an existing codebase (brownfield) that must be documented and extended instead of rebuilt.
- The user asks for BRD, PRD, SRS, SAD, HLD, LLD, DDD, ERD, API spec, UI/UX spec, TDD, test plan, deployment plan, operations runbook, or DRP.
- The user asks to break development into phases or to execute a phase plan.
- The user asks to verify deploy readiness or the security posture of a project.

Choose the project mode in Round 0. Full includes every document. Lean retains the operations runbook and a smaller agent pack. Custom permits selected omissions. Every mode requires all approvals and gates. Round 0 also asks for the **output language** (`Bahasa Indonesia` or `English`); the answer is recorded in the Project brief row `Output language` and drives the remaining questions, generated documents, reports, and summaries, while canonical headings, labels, IDs, and filenames stay English.

## When not to use

Say so plainly and stop, or offer Lean mode only, when: the user wants a quick one-off script, throwaway prototype, or spike; the work is a small fix in an existing repository; nobody will write or maintain the code; an organization already mandates a conflicting process; the user expects legal certification, penetration testing, an SLA, or runtime protection; or a fully unattended pipeline leaves no human to sign off. The four staged approvals and `G1-14` confirmation can never be auto-approved. Point the user to `examples/link-checker` when they want to see a finished Lean-mode project before deciding.

## Hard rules (never bypass)

Hard rules, mandatory security controls, required approvals and applicable gate checks cannot be waived. Only residual risks outside those requirements may be accepted by the user in writing with an owner and expiry.

1. **Backup 3-2-1-1-0**: at least 3 copies of data, 2 different media types, 1 offsite, 1 immutable or offline, and **0 errors** in the latest restore test.
2. **Separate access**: production and backup must use different credentials, roles, and accounts. One key must never control both.
3. **MFA everywhere**: privileged accounts, cloud consoles, repository hosting, and backup systems require MFA/2FA.
4. **Accounts**: service accounts are non-human, least-privilege, and rotatable. User accounts are separate. No shared logins.
5. **Secrets**: `.env` and secrets never enter git. Use a secret manager, keep `.env.example`, and run secret scanning in CI.
6. **Database**: normalize to 3NF minimum (BCNF where practical). Any denormalization must be documented with a reason.
7. **Security gates**: no deploy until Gate 2 in `references/security-gates.md` passes. No "done" until Gate 3 passes. These gates apply in every project mode (Full, Lean, and Custom subset).
8. **Sequential phases**: execute one phase at a time, verify it, update the tracker, then continue.
9. **Optional integrations are opt-in**: ask via the interactive question tool (or its plain-text fallback) in discovery Round 4, following `references/question-tools.md`, install third-party skills (`ui-ux-pro-max`, `security-audit`) only on an explicit "yes", and preserve existing installations. When screen designs or a design system/brand already exist, recommend `No, skip` for `ui-ux-pro-max`; if installed anyway, use it only for UX, accessibility, and stack guidance — never to replace the existing visual design.
10. **Staged user verification before coding**: verify documents in four ordered stages recorded in `docs/00-index.md` §2.1–§2.3 — Stage 1 business scope (`00-index` brief + §1.1 scope contract, `01-brd`, `02-prd`) before derived documents are filled; Stage 2 requirements & architecture; Stage 3 quality & delivery; Stage 4 execution pack (agent pack, `AGENTS.md`, phase plan, requirements checklist). Never present all 14 documents at once. Wait for the user's explicit approval after each stage before filling the next. Never start Phase 4 or a related stage without all four stages Approved, the documents required for that stage verified in §2.3, the verification coverage map (§2.6) updated, and Decisions to confirm (§2.4) initialed.
11. **No silent guessing**: while filling documents, mark critical unknowns (auth, sensitive data, money, compliance, retention, backup/DR) with `[NEEDS CLARIFICATION: <question>]` and non-critical defaults with `[ASSUMPTION: <statement>]`. List every assumption and key decision in `docs/00-index.md` §2.4 Decisions to confirm for the user's initials, and run `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` to surface every marker for the current stage. Resolve clarifications before each stage sign-off; never guess a critical requirement.
12. **Scope guard**: the agent-facing scope contract lives in `docs/00-index.md` §1.1 (allowed paths, forbidden actions, approved dependencies). No code outside the approved scope; out-of-scope work becomes a `CR-xx` change request that needs user approval. See `references/scope-guard.md`.
13. **Execution readiness**: no Phase 4 work until `docs/checklists/pre-execution.md` is complete with evidence, the active phase passes the Definition of Ready, the preflight passes, and the user confirms `G1-14`. A checklist is not a substitute for user sign-off.
14. **Project memory**: read `docs/agents/14-project-memory.md` at the start of every session/phase and write a session handoff before ending one. Append-only, evidence-linked, no secrets or PII. See `references/memory-protocol.md`.
15. **Web launch readiness (projects with a web UI)**: define page goals/CTAs, contact, forms, privacy policy, SEO/share metadata, analytics, and compatibility requirements in the docs (`G1-15`), then pass `docs/checklists/web-launch.md` (`WL-01`–`WL-20`) with evidence before deploy (`WR-01`) and re-check live items after deploy (`PD-09`). Failing applicable items block deployment. Projects without a web UI record `N/A — no web UI`. See `references/checklists/web-launch.md`.
16. **Existing assets are source of truth**: when a design, design system/brand, architecture document, or repository already exists, read it and record it before proposing changes. Existing design files, reference documents, and untouched code paths are read-only unless the scope contract allows edits. Never redesign, overwrite, or rewrite existing assets from scratch without the user's explicit approval; record conflicts, accessibility problems, and undocumented parts as findings or `[NEEDS CLARIFICATION]`, not silent changes.
17. **Efficient code, not bloated code**: while executing a phase, write the smallest readable code that satisfies the task, acceptance criteria, and security rules. Search the repository and the standard library/framework/existing dependencies first and reuse or extend instead of creating near-duplicates. No speculative abstractions, pass-through wrappers, one-caller helpers, generic `utils` grab-bags, dead code, unused dependencies, or "AI-style" narrating comments, banners, and placeholder stubs. Prefer the smallest correct diff in existing files and never reformat or rewrite unrelated working code. Size trigger: roughly 150+ net new lines, a new file over ~200 lines, or a function over ~50 lines means stop, simplify, or record in the task evidence why the size is required; report the net diff size in the phase evidence. Concise is not cryptic — never drop input validation, error handling, typing, accessibility, security, or tests to save lines. Enforced by `AGENTS.md` (Code efficiency), `docs/agents/00-project-rules.md` §6, `docs/agents/17-coding-standard.md` §3.1 (Full/Custom), the backend/frontend/QA roles, the converge check, and the reporter summary.

## Workflow

### Phase 0 — Discovery

Ask, do not assume. Use the question bank and option lists in `references/discovery.md`.

**How to ask**: use the harness's structured question tool when available (OpenCode `question`, Claude Code `AskUserQuestion`, Codex `request_user_input`, Antigravity `ask_question`, Gemini CLI `ask_user`, GitHub Copilot `askQuestions`, Cursor `AskQuestion`, or another multiple-choice prompt) so questions appear as selectable options with a free-text answer always available. Follow the portable contract in `references/question-tools.md`: at most 3 questions per call, header ≤12 characters, 2–3 options (2–4 for multi-select), recommended option first. `references/discovery.md` already splits the rounds into batches of at most 3 questions (Rounds 1A–5D; Rounds 5C–5D cover web visibility, conversion, contact, and analytics and are asked only for projects with a web UI); ask the first rounds in the language of the user's first message and, after Q0.2, in the selected output language; wait for each batch before sending the next. If the tool is missing, disabled, fails, or returns an auto-skipped answer, ask the same batch as a plain-text numbered list. Tell the user once at the start, in the language of their first message, that they can reply `default` for the recommended options in the current round or `default for the rest` for remaining rounds except Round 4 and Q0.2 (for Indonesian: `default` / `default untuk sisanya`; `rekomendasi` is also accepted); questions without a recommended option (for example output language, existing design/docs/code, sensitive data, compliance, timeline, or deploy target) still need an explicit answer.

Round 0 asks two questions together when the tool allows: **Q0.1 project mode** (header `Mode`): `Full blueprint (Recommended)`, `Lean mode`, or `Custom subset`; and **Q0.2 output language** (header `Language`): `Bahasa Indonesia` or `English`, with **no recommended option**. If the user already wrote "lean mode" / "mode lean" or asked for specific documents in their first message, skip Q0.1 and use that mode; confirm it in the summary. For a clearly small or solo project, follow the small-project variant in `references/discovery.md` Round 0: move `Lean mode` first and mark it `(Recommended)` so the generated documents are realistically read in full. Record the mode in the Project brief (`Project mode`); `default` selects the recommended mode option. Never infer the output language silently and never answer Q0.2 with `default` or `default for the rest`; ask it explicitly unless the user already stated it in their first message, then confirm it. Record the answer as `Bahasa Indonesia` or `English` in the Project brief (`Output language`). From that point, ask the remaining discovery rounds, write document prose, reports, and summaries in the selected language; keep canonical English headings, table headers, field labels, status values, markers, IDs, document codes, and filenames unchanged. Deterministic script output stays canonical English; explain results in the selected language. Switch only if the user explicitly asks. See `references/discovery.md` Round 0 for what Lean mode skips and which defaults it records; never let a mode weaken a security gate or skip user verification.

Round 1C asks what already exists — design or brand assets, documents or architecture, and code or repository. None of those questions has a recommended option, so ask them explicitly. When assets exist, ask the user for links, exports, or file paths before Round 2; record the sources in the Project brief (`Design source`, `Existing docs & code`) and in `09-uiux-spec.md` §9. Treat them as source of truth: read them before asking questions they already answer, confirm the summary with the user, copy shared local design references into `docs/design/` only with consent, and never commit secrets, customer data, or PII.

Round 4 is excluded from all defaults. Empty answers, auto-replies and preselected options never authorize installation or use. Require a separate explicit yes for each integration. Check existing installs first and obtain separate permission for updates. Lean skips Round 4 and records `No — lean mode` twice.

In Full and Custom, use Round 4 after stack selection to ask whether to install and use the optional `ui-ux-pro-max` (only if the project has a UI) and `security-audit` skills — see `references/integrations.md`. If screen designs or a design system/brand already exist, present Q4.1 with the existing-design variant from `references/discovery.md` (`No, skip` recommended; `ui-ux-pro-max` must never replace the existing visual design). Install only when the user agrees, then record the choices in the "Integrations" table of `docs/00-index.md`.

Confirm: project mode, output language, business goals, users, features, sensitive data, scale, timeline, deploy target, compliance, integrations, **existing assets** (design, documents/architecture, code/repository — or none), **tech stack** (frontend, backend, database, hosting, CI/CD, auth), and for web UIs the web visibility, primary conversion goal, contact channel, and analytics choice.

Do not scaffold until the user answers or explicitly accepts proposed defaults. Record the answers in the "Project brief" section of `docs/00-index.md` and the as-is baseline sections (`04-sad.md` §1.1, `09-uiux-spec.md` §9, `11-test-plan.md` §1.1).

### Phase 1 — Scaffold

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the absolute target directory where `docs/00-index.md` will live. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

```sh
# Choose full or lean once. For Custom, start from full.
MODE=full
bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "<Project Name>" --mode "$MODE"
```

This creates `docs/` with 15 templates, `docs/agents/` with the vibe coding pack, `docs/checklists/requirements.md`, `docs/checklists/pre-execution.md`, `docs/checklists/web-launch.md`, `docs/design/` (optional existing-design references), `README.md`, `AGENTS.md`, `.env.example`, and `.gitignore`.

If the user's installation or project behaves unexpectedly, run `bash "$SKILL_DIR/scripts/doctor.sh"` (or add `"$PROJECT_DIR"` to also check the project's mode, output language, and validator status) and report the failed check plainly before continuing.

**Lean mode (`--mode lean`)**: creates only the core documents (`00-index`, `01-brd`, `02-prd`, `03-srs`, `04-sad`, `07-ddd`, `08-api-spec`, `09-uiux-spec`, `11-test-plan`, `12-deployment-plan`, `13-operations-runbook`, `14-drp`; the API/UI specs stay conditional) and the core agent pack (`README`, `00-project-rules`, `03-orchestrator`, `04-planner-agent`, `12-reporter-agent`, `14-project-memory`, `15-workflow`, `20-roadmap`). It sets `Project mode` to `Lean mode` in `00-index.md` and marks `05-hld`, `06-lld`, and `10-tdd` `N/A` in the tracker. `validate-docs.sh` reads the mode from `00-index.md` and requires only the documents the mode generates. Security gates, checklists, and user verification are unchanged. Upgrading later to the Full blueprint is a `CR-xx` change request that adds the skipped documents.

**Custom subset** — Start from Full and set `Project mode` to `Custom subset`. Keep the full agent pack. In Lean or Custom only, mark omissions in §2.3 and §3 as `N/A`, with §2.6 reasons `N/A — lean mode` or `N/A — custom subset` for 05, 06 and 10, `N/A — no API` for 08 and `N/A — no UI` for 09. Preserve existing files. A smaller set is a draft and cannot unlock coding. To expand Lean, approve a change request, change the mode row, rerun the Full scaffold without FORCE and refresh all three sections.

**Existing repository (brownfield)**: run the scaffold from the existing repository root. Existing files are skipped by default and never overwritten; `FORCE=1` overwrites them, so use it only with the user's explicit approval. Map existing documents into the blueprint structure instead of duplicating them, keep existing design references in `docs/design/` or link them from `09-uiux-spec.md` §9, and preserve the project's existing README and agent instructions.

**Language** — Use the Q0.2 `Output language` (`Bahasa Indonesia` or `English`) for explanations, answers, document prose, examples, reports, and summaries. Preserve canonical English headings, table headers, field labels, required anchor terms, status values, marker names, IDs, file names and paths — keep those English labels even in Indonesian documents. Translate discovery prompts into the active language (the first-message language before Q0.2, then the selected output language) and recheck option and header limits after translation.

### Phase 2 — Fill documents in ordered stages

Complete the generated templates in `references/document-templates/` inside `docs/` in four ordered stages. Initialize memory in Stage 1 and complete it in Stage 4. Never fill a later stage until the previous stage is Approved in `docs/00-index.md` §2.3, and never ask the user to review all 14 documents at once.

| Stage | Fill | Unlocks |
|---|---|---|
| 1 — Business scope | `docs/00-index.md` (project brief, tech stack, scope contract §1.1, §2.4 decisions, §2.6 coverage, §6 initial ADR and tracker setup), `docs/01-brd.md`, `docs/02-prd.md` | Filling derived documents (Stage 2) |
| 2 — Requirements & architecture | `docs/03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Filling delivery documents (Stage 3) |
| 3 — Quality & delivery | `docs/10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Creating the phase plan and Stage 4 execution pack |
| 4 — Execution pack | Vibe coding pack in `docs/agents/`, `AGENTS.md`, `docs/checklists/requirements.md`, and the phase plan (`references/phase-planning.md`) | Coding (Phase 4), after execution readiness |

Lean mode and Custom subset fill only generated documents; documents marked `N/A` in the tracker are skipped. For Stage 4, complete only the files present in the selected vibe coding pack in `docs/agents/` using `references/vibe-coding/`, in reading order: `00-project-rules` → `15-workflow` → `01-system-overview` → `20-roadmap` → role docs `03`–`12` → standards `16`–`18` → `14-project-memory`.

After filling each stage, run the checks in Phase 2.5, present that stage to the user, and wait for explicit approval recorded in `docs/00-index.md` §2.3 (stage and document rows) with §2.6 coverage-map rows updated. Only after Approved, fill the next stage. If the user requests changes, update that stage's documents, rerun the checks, and re-confirm.

Rules:

- Never silently guess a critical requirement. Use the markers from `references/clarify.md`: `[Fill: ...]` (template placeholder to replace), `[NEEDS CLARIFICATION: <question>]` (critical unknown — ask the user, do not guess), `[ASSUMPTION: <statement>]` (non-critical default for the user to confirm).
- No `[Fill: ...]` placeholders left in a stage's documents when that stage is presented for sign-off.
- Cross-reference related documents and keep IDs consistent (`BR-01`, `FR-01`, `TC-01`, ...).
- DDD must include the ERD (Mermaid) and the normalization rationale.
- SAD must map the 3-2-1-1-0 backup architecture; DRP must include a step-by-step restore procedure and a test schedule.
- Security requirements belong in SRS and SAD, not only in the gate checklist.
- The 14 project documents remain the canonical source. `docs/agents/02-architecture.md` and `docs/agents/19-deployment.md` are indexes/pointers to the canonical docs — do not duplicate their content.
- Keep `docs/agents/` consistent with the project docs and fill its status tracker.
- In Stage 1, fill `docs/00-index.md` §1.1 scope boundaries from the BRD/PRD and discovery answers, and create the initial entries in `docs/agents/14-project-memory.md` (project invariants, first ADRs, existing-asset sources and baseline test result, glossary, constraints, initial handoff) following `references/memory-protocol.md`.
- List every `[ASSUMPTION: ...]` and every key non-obvious decision in `docs/00-index.md` §2.4 Decisions to confirm for the user's initials, and update the §2.6 verification coverage map for the files completed in each stage (`User`, `Agent`, `Validator`, or `N/A — lean mode`).
- **Existing design (source of truth):** if Round 1C reports screen designs or a design system/brand, read the sources listed in `09-uiux-spec.md` §9 during Stage 2 and extract them instead of inventing: tokens, typography, spacing, components, and brand assets go into §10–§14 with the source recorded; reuse existing components and tokens. Do not redesign, restyle, or replace the existing design without explicit user approval. Measure contrast and accessibility as found; record failures and gaps as findings with an owner in §17 or as `[NEEDS CLARIFICATION]` — not silent fixes.
- **Existing docs, architecture, and code:** fill `04-sad.md` §1.1 (as-is baseline) from the sources, record the current stack and components, existing ERD/schema (`07-ddd.md`), existing API contracts (`08-api-spec.md`), and the baseline test/build result (`11-test-plan.md` §1.1). Mark new or changed parts as to-be, list conflicts or undocumented parts as `[NEEDS CLARIFICATION]`, and list existing paths in the scope contract (`00-index.md` §1.1) as read-only unless the active phase edits them. Do not rewrite working code, schemas, or docs from scratch without explicit approval.
- If `ui-ux-pro-max` is enabled, load it and use its design-system and UX guidance to fill `09-uiux-spec.md` (record tokens/styles and link any persisted `design-system/` files). If the project already has a design or brand, use it only for UX, accessibility, and stack guidance and keep the existing design as source of truth. If it is not enabled, fill the template from the project brief and existing design sources only.
- For web UIs, fill `09-uiux-spec.md` §4–§6 and §10–§15 (page goals/CTAs, contact and trust proof, forms and confirmation, contrast, mobile real-device rules, SEO/share metadata, analytics), `02-prd.md` §10 (conversion goal, contact channels, social proof sources), `03-srs.md` NFR-13–NFR-16, `11-test-plan.md` §9 (compatibility matrix and web launch tests), and plan the web checks in `12-deployment-plan.md` §10. Keep actual test and launch results `Not yet due` until Gate 2 or Gate 3. Otherwise record `N/A — no web UI`.

### Phase 2.5 — Per-stage clarify and consistency check

Run these commands before each stage sign-off. Use the cumulative document set through the current `STAGE`.

```sh
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"
```

1. **Clarify** — follow `references/clarify.md` on the current stage's documents. Scan for ambiguity, ask at most 5 high-impact questions (in batches of at most 3, using the portable protocol in `references/question-tools.md`), write the answers back into the documents, and resolve every critical `[NEEDS CLARIFICATION]` marker. Waived items are rewritten as `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4. List every remaining `[ASSUMPTION]` and key decision in §2.4 Decisions to confirm for the user's initials.
2. **Deterministic checks** — fix every `ERROR` and list every `[ASSUMPTION]` printed by the digest in §2.4 Decisions to confirm. Scans cover blueprint-managed Markdown only (`docs/` plus scaffold-marked root `README.md`/`AGENTS.md`), so repo-owned Markdown such as `CHANGELOG.md` and `vendor/` is ignored; use `.blueprintignore` or `--exclude` for legacy files under `docs/`, and `--include` to scan an extra file.
3. **Consistency check** — before Stage 4 sign-off, before coding, and before Gate 2, run the full analysis in `references/consistency-check.md` with full-project `validate-docs.sh` and `review-digest.sh`. Fix CRITICAL/HIGH findings (with user approval) and rerun until the validator reports no `ERROR` and the report has zero open CRITICAL/HIGH findings. Record the report path as Gate 1 evidence (`G1-12`).
4. In Stage 4, ask the user to review the reviewer-owned checklist `docs/checklists/requirements.md` (`G1-13`). The AI must never tick reviewer checkboxes.
5. Update `docs/00-index.md` §2.6 coverage map for every file verified in the stage (`User`, `Agent`, `Validator`, or `N/A — lean mode`), present the stage with a one-line reason per document and the digest, and wait for the user's explicit approval recorded in §2.3. After approval update all due rows, including §3 to `Approved`. User-owned rows require `Verified` in §2.6. Reserve `Agent-checked` for agent or validator rows. Keep future evidence `Not yet due` until its deadline.

### Phase 3 — Phase plan (Stage 4)

Run after Stage 3 — Quality & delivery is Approved. Follow `references/phase-planning.md`. Create `docs/phases/phase-NN-<name>.md` files, each with scope, tasks, acceptance criteria, security checks, and dependencies. Use the traceable task format in the phase template with backticked paths, tests first, checkpoints per group, and MVP (P1) slices first. Fill the trackers in `docs/00-index.md` and `docs/agents/20-roadmap.md`; the roadmap and phase files must agree.

#### User verification — Stage 4 sign-off (blocking before coding)

When the agent pack, `docs/checklists/requirements.md`, and phase plan are ready:

- Run the full consistency check (`references/consistency-check.md` with full `validate-docs.sh` and `review-digest.sh`) and confirm Stages 1–3 are Approved in `docs/00-index.md` §2.3, Decisions to confirm (§2.4) are initialed, and the consistency report has zero open CRITICAL/HIGH findings.
- Ask the user to verify Stage 4 (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, `AGENTS.md`, the phase plan `docs/phases/phase-*.md`, and the reviewer-owned `docs/checklists/requirements.md`), share the review digest, and record approval in §2.3 (stage and document rows) with §2.6 coverage-map rows updated to `Verified`, `Agent-checked`, or `N/A — lean mode`.
- Follow §2.2 of `docs/00-index.md`. Re-confirm changed documents in §2.3 before their related work. Check `05-hld.md` and `06-lld.md` before implementation, `09-uiux-spec.md` before UI work, `10-tdd.md` before technical coding, `11-test-plan.md` before QA, and `12-deployment-plan.md` and `13-operations-runbook.md` before Gate 2. Confirm `docs/checklists/web-launch.md` at Gate 2 for web UIs. Skip only valid `N/A` rows.
- Do not start Phase 4 until all four stages are Approved in §2.3, Decisions to confirm are initialed, the §2.6 coverage map has no unexplained `Pending` rows, the consistency check is clean, and Gate 1 passes. If the user requests changes, update the affected documents, rerun clarify/consistency checks, refresh the coverage map and Decisions to confirm, and re-confirm.

**Execution readiness**

1. Repeat full consistency and read memory. Verify the Definition of Ready and replace the wildcard in §4 and §2.5 with the real phase file. Keep phase status consistent across records.
2. Prepare all 28 PRE items with evidence and sign the Agent row. Leave user fields and §2.5 confirmation `Not yet due`. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare`. Resolve every error.
3. Only after `PREPARED` ask for explicit G1-14 confirmation. Record the name and date in PRE and §2.5, mark the PRE coverage row `Verified` and record Gate 1 `Passed` with dated evidence referencing `G1-12` and the report path.
4. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"`. Only `READY` permits coding. Repeat for the active phase when the phase or evidence changes.

### Phase 4 — Sequential execution

- Before dispatching the first task: run the preflight, read `docs/agents/14-project-memory.md` (last handoff, open questions, relevant ADRs), and confirm the active phase's Definition of Ready.
- Execute exactly one phase per iteration, following the agent roles in `docs/agents/03-orchestrator.md` and the loop in `docs/agents/15-workflow.md`.
- Start only when all previous phases are Done, the active plan meets the Definition of Ready, all four stages in `docs/00-index.md` §2.3 are Approved (documents required for that stage verified), Decisions to confirm (§2.4) are initialed, the verification coverage map (§2.6) has no unexplained `Pending` rows, and `G1-14` is confirmed.
- Enforce the scope contract (`docs/00-index.md` §1.1). Stop out-of-scope work, record a `CR-xx`, and ask the user.
- Write efficient code per hard rule 17 and `AGENTS.md` → Code efficiency: reuse existing code and the standard library first, make the smallest readable diff in existing files, delete dead code and duplication in the same change, and avoid speculative abstractions, pass-through wrappers, boilerplate, and narrating comments. Before marking a task Done, review the size trigger (~150+ net new lines, a new file over ~200 lines, or a function over ~50 lines), simplify if possible, and record the net diff size in the phase evidence. Never trade validation, error handling, typing, accessibility, security, or tests for fewer lines.
- If `ui-ux-pro-max` is enabled, load it for UI phases. When a design already exists, use it only for UX, accessibility, and stack guidance and keep the existing design as source of truth. If `security-audit` is enabled, use its diff review mode for changes when practical.
- Before marking a phase Done, run the converge check in `references/converge.md`: assess code, tests, and docs against the phase's intent, check code economy (duplication, dead code, unused dependencies, speculative abstraction), append remaining gaps to the phase file as `CT-xx` tasks (append-only), and re-check until the verdict is `Converged`.
- After each phase: run tests, update `docs/checklists/web-launch.md` evidence for touched web pages (or `N/A — no web UI`), record evidence, update `docs/00-index.md` and `docs/agents/14-project-memory.md` (decisions, lessons, session handoff), summarize the result, and ask to proceed.
- After the last phase is Done and the handoff is current, run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` and resolve every error before Phase 5. Only `CLOSEOUT READY` proves every phase row and file is Done with dates, evidence, checked tasks/AC/SC, and recorded local web-launch evidence (or `N/A — no web UI`). `--closeout` does not pass Gate 2 or Gate 3; record those separately.

### Phase 5 — Pre-deploy gate

Repeat the full consistency review before deployment. Run Gate 2 in `references/security-gates.md`: reduce attack surface, harden access, visibility & recovery, plus the 3-2-1-1-0 backup design, MFA, account separation, secret scanning, the final converge verdict across all phases (`VR-11`), and the memory audit (`VR-12`).

For projects with a web UI, complete `docs/checklists/web-launch.md` (`WL-01`–`WL-20`: real-phone check, page goals and specific CTAs, working links, helpful 404, contrast, real social proof, forms and confirmation, privacy policy, unique titles/meta/OG/favicon/alt text, robots.txt/noindex, sitemap, analytics, cross-browser testing) and record the summary and `WR-01` in `docs/12-deployment-plan.md` §10. Any failing applicable item blocks deployment. Projects without a web UI record `N/A — no web UI`.

If `security-audit` is enabled, attach its report and fix critical/high findings. An unavailable audit blocks VR-09 until the user explicitly disables it in §1.3 and §2.4 and the built-in gates are rechecked.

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
├── .project-blueprint.json    # scaffold version + hashes of untouched template files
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
    ├── design/
    │   └── .gitkeep            # optional existing-design references (Figma exports, screenshots, tokens)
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

Full blueprint layout is shown. Lean mode omits `05-hld.md`, `06-lld.md`, `10-tdd.md` and the non-core agent files, and uses the lean agent index (`references/scaffold/agents-readme-lean.md`). Every generated Markdown file ends with a version marker such as `<!-- project-blueprint: v1.14.0 -->`; `.project-blueprint.json` records the scaffold version from `VERSION` and the SHA-256 of every untouched template file so `upgrade.sh` can tell safe updates from user-edited files.

## References

| File | Use |
|---|---|
| `QUICKSTART.md`, `QUICKSTART.id.md` | Short install-to-first-run guide and troubleshooting for users (English / Bahasa Indonesia) |
| `references/glossary.md` | Plain-language map of documents, roles, markers, gates, IDs, statuses, scripts, and phrasing for users |
| `references/discovery.md` | Question bank for Phase 0 (batches of at most 3 questions) |
| `references/question-tools.md` | Portable question protocol: harness matrix, limits, field mapping, plain-text fallback, recovery rules |
| `references/clarify.md` | Marker semantics, ambiguity scan, targeted clarify questions (before each stage sign-off in Phase 2.5) |
| `references/consistency-check.md` | Read-only cross-document analysis report format and severity (Phase 2.5; full pass before Stage 4 sign-off, before coding, and before Gate 2) |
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
| `scripts/doctor.sh` | Check the installation (`bash scripts/doctor.sh`) and, with a project path, mode, output language, and validator status |
| `scripts/validate-docs.sh` | Deterministic checks (default scan: `docs/` + scaffold-marked root `README.md`/`AGENTS.md`; `--stage 1-4`, `--include`, `--exclude`, `.blueprintignore`): placeholders, fences, links, diagrams, exact `00-index.md` status tokens, secrets hygiene |
| `scripts/review-digest.sh` | Lists every `[ASSUMPTION]`, `[NEEDS CLARIFICATION]`, and unresolved placeholder for a stage (`--stage 1-4`, `--include`, `--exclude`) for Decisions to confirm (§2.4) |
| `scripts/preflight.sh` | Deterministic execution-readiness check before Phase 4 (`--prepare`, then final `READY`) and phase closeout after the last phase (`--closeout`) |
| `scripts/upgrade.sh` | Refreshes a project generated by an older scaffold (`--dry-run`, `--quiet`): untouched files are updated in place, edited files and legacy projects without `.project-blueprint.json` get `<file>.blueprint-new` and are never overwritten |
| `scripts/trace-report.sh` | Read-only requirement → task → AC/SC → test case → evidence matrix (`--strict`, `--quiet`); errors on untraced FRs, undefined tags, unmapped AC/SC, unknown test requirements, and missing evidence paths; `--strict` turns warnings into failures |
| `examples/link-checker/` | Finished Lean-mode example project (see `examples/README.md`) that passes `validate-docs.sh`, `preflight.sh --closeout`, and `trace-report.sh --strict` |
| `VERSION` | Single source of the skill version used for the version marker and manifest |
| `commands/project-blueprint.md` | Slash-command template for `/project-blueprint <request>` (OpenCode: `~/.config/opencode/commands/` or `.opencode/commands/`; Claude Code: `~/.claude/commands/` or `.claude/commands/`) |

## Portability

This skill uses only Markdown instructions and small bash scripts (`scripts/scaffold.sh`, `scripts/upgrade.sh`, `scripts/validate-docs.sh`, `scripts/review-digest.sh`, `scripts/trace-report.sh`, `scripts/preflight.sh`, `scripts/doctor.sh`) with shared Perl helpers and Git for repository checks. Interactive questions use whichever structured question tool the harness exposes, mapped to one portable contract (`references/question-tools.md`), with a numbered plain-text fallback, so it works in any harness that supports Agent Skills (`SKILL.md`). Discovery Q0.2 asks explicitly whether the remaining questions, generated documents, reports, and phase summaries should use `Bahasa Indonesia` or `English` (recorded in `00-index.md` `Output language`; no default answer), while template headings stay canonical English and document codes, filenames, table labels, and IDs stay unchanged so agents and tools can parse them consistently.
