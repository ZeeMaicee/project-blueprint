# 00 — Project Rules

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

Before Stage 4 sign-off, before coding, and before Gate 2, run the full validator and digest without `--stage` plus the manual consistency review. Repeat after relevant changes. Resolve all errors and open CRITICAL/HIGH findings.

After Stage 4 approval, prepare the PRE checklist and §2.5 evidence for the active phase. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare`. On `PREPARED`, obtain the user's G1-14 confirmation, record PRE sign-off, §2.5 and §2.6, then record Gate 1 as Passed with dated G1-12 report evidence. Require `READY` from `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` before coding.

Hard rules, mandatory security controls, required approvals and applicable gate checks cannot be waived. Only residual risks outside those requirements may be accepted by the user in writing with an owner and expiry.

| Field | Value |
|---|---|
| Project | Link Checker |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Approved |
| Created | 2026-12-10 |
| Source of truth | `docs/00-index.md`, this pack |

## 1. Source of truth

Read in this order before doing anything:

1. `docs/agents/00-project-rules.md` (this file)
2. `docs/00-index.md` — brief, scope boundaries (§1.1), user verification checklist (§2), trackers, gates
3. `docs/agents/14-project-memory.md` — last handoff, open questions, relevant ADRs
4. `docs/01-brd.md` → `docs/14-drp.md` — project documentation
5. `docs/agents/` — roles, workflow, standards
6. `docs/phases/` — the active phase

Write user-facing messages, document prose, reports, and summaries in the `Output language` recorded in `docs/00-index.md` (`Bahasa Indonesia` or `English`). Keep canonical English headings, table headers, field labels, status values, markers, IDs, document codes, filenames, and script output unchanged.

If code and docs disagree, **stop and ask**. Do not silently pick one.

## 2. User verification gate (before any code)

- The user verifies documents in **four ordered stages** recorded in `docs/00-index.md` §2.1–§2.3. Fill and present **one stage at a time**; never present all 14 documents at once and never fill a later stage's documents until the previous stage is Approved.
- No code is written (Phase 4) until all four stages are Approved in `docs/00-index.md` §2.3 and Gate 1 passes.

| Stage | Documents the user verifies | Unlocks |
|---|---|---|
| Stage 1 — Business scope | `00-index.md` (project brief, tech stack, scope contract §1.1), `01-brd.md`, `02-prd.md` | Filling derived documents (Stage 2) |
| Stage 2 — Requirements & architecture | `03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Filling delivery documents (Stage 3) |
| Stage 3 — Quality & delivery | `10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Creating the phase plan and execution pack (Stage 4) |
| Stage 4 — Execution pack | `00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, `AGENTS.md`, the phase plan (`docs/phases/phase-*.md`), and the reviewer checklist `docs/checklists/requirements.md` | Coding (Phase 4), after execution readiness |

- Before each stage sign-off: clarify has resolved every critical `[NEEDS CLARIFICATION]` marker in that stage, and the scoped checks pass (`bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"` and `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"`; no unresolved placeholders or errors in the stage). Before Stage 4 approval the full consistency check has zero open CRITICAL/HIGH findings.
- Follow §2.2 of `docs/00-index.md`. Re-confirm changed documents in §2.3 before their related work. Check `05-hld.md` and `06-lld.md` before implementation, `09-uiux-spec.md` before UI work, `10-tdd.md` before technical coding, `11-test-plan.md` before QA, and `12-deployment-plan.md` and `13-operations-runbook.md` before Gate 2. Confirm `docs/checklists/web-launch.md` at Gate 2 for web UIs. Skip only valid `N/A` rows.
- Before the first line of code: complete `docs/checklists/pre-execution.md`, confirm it with the user, and record `G1-14` in `docs/00-index.md` §2.5.
- Record each stage decision (`Pending` / `Approved` / `Changes requested`) and document decision (`Pending` / `Verified` / `Changes requested` / `N/A`) in `docs/00-index.md` §2.3, refresh the §2.6 verification coverage map, and list every `[ASSUMPTION]` and key decision in §2.4 Decisions to confirm for the user's initials. If the user requests changes, update that stage's documents, re-run clarify and the relevant checks, re-confirm, and update the sign-off rows.
- Deterministic scans cover blueprint-managed Markdown only (`docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker `<!-- project-blueprint:scaffold -->`); use `.blueprintignore` or `--exclude` for legacy Markdown under `docs/`, and `--include` to scan an extra file.
- Never assume approval. Wait for the user's explicit confirmation of each stage.

## 3. Scope rules

- The agent-facing scope contract is `docs/00-index.md` §1.1. Read it before editing anything.
- Only edit paths listed as allowed. Treat everything else as read-only.
- Do not add dependencies, services, data stores, or paid resources without explicit approval.
- Do not access production, run destructive database commands, force-push, or change infrastructure outside the active phase.
- Do not change documents to match code, and do not weaken tests, acceptance criteria, or security checks to make work pass.
- Out-of-scope work stops the phase. Record a `CR-xx` in the active phase file (or `docs/00-index.md` §8 for cross-phase changes), assess impact, ask the user, then update the documents, phase file, and memory after approval.
- Never store secrets, tokens, credentials, or personal data in code, docs, tests, logs, or memory.

## 4. Execution rules

- One phase at a time. No parallel phase work.
- Confirm all four stages are Approved in `docs/00-index.md` §2.3 and `G1-14` is confirmed in §2.5 before the first phase.
- Run final preflight for the active phase before coding. Fix every error.
- Confirm the active phase passes the Definition of Ready: dependency Done, phase file complete, tests-first plan, test baseline, rollback/restore known, memory read.
- Read the active phase file and its acceptance criteria before coding.
- No scope creep. Record change requests in the phase file and ask the user.
- While filling documents: fill one stage at a time, wait for its sign-off, and never guess a critical requirement (auth, sensitive data, money, compliance, retention, backup/DR). Use `[NEEDS CLARIFICATION: <question>]`; mark non-critical defaults as `[ASSUMPTION: <statement>]` and list them in `docs/00-index.md` §2.4 Decisions to confirm.
- Phase tasks use the traceable format `T-001 [P] [FR-xx] [path] ...` (see `04-planner-agent.md`). Tests come before implementation; P1/MVP slices come first.
- Before marking a phase Done, run the converge check (`references/converge.md`): append remaining gaps as `CT-xx` tasks (append-only, never rewrite existing tasks) until the verdict is `Converged`,.
- Update `docs/00-index.md` and `docs/agents/14-project-memory.md` after every phase.
- Evidence before "done": tests, logs, screenshots, links.
- Never delete documentation to "clean up".

## 5. Security rules (non-negotiable)

- Backup **3-2-1-1-0**: 3 copies, 2 media, 1 offsite, 1 immutable/offline, **0 restore errors**.
- MFA for privileged accounts, cloud, repos, and backups.
- Production and backup access stay separate (credentials, roles, accounts).
- Service accounts are non-human, least privilege, rotatable; user accounts are separate.
- `.env` and secrets never enter git. Use a secret manager and `.env.example`.
- Database at 3NF/BCNF; document any denormalization.
- No deploy without Gate 2; no "done" without Gate 3.
- Reduce attack surface, harden access, visibility & recovery — every release.

## 6. Code rules

- Write the smallest readable code that solves the task (`17-coding-standard.md` §3.1): reuse existing code and the standard library/framework first; no speculative abstractions, pass-through wrappers, duplicate helpers, dead code, unused dependencies, or "AI-style" narrating comments and banners.
- Prefer editing existing files with the smallest correct diff; never reformat or rewrite unrelated working code.
- Size trigger: a change of roughly 150+ net new lines, a new file over ~200 lines, or a function over ~50 lines means stop and simplify, or record in the task evidence why the size is required. Report the net diff size when closing a task.
- Concise is not cryptic: never drop validation, error handling, typing, accessibility, security, or tests to save lines.
- Follow `17-coding-standard.md` and `18-testing-standard.md`.
- Every change has tests; never disable a failing test to pass.
- No debug code, commented-out blocks, or secrets in logs.
- Parameterized queries only. Validate input server-side.
- Keep commits small and focused; use the commit convention.
- For web UIs, follow `docs/09-uiux-spec.md`: one primary goal per page, specific CTA copy, visible labels, contrast-checked colors, functional alt text, real trust proof, helpful 404, privacy policy links, and metadata/analytics per spec.
- Before deploying a web UI, complete `docs/checklists/web-launch.md` with evidence (`WR-01`); never hardcode generic CTAs, fake proof, light-gray-on-white text, or undisclosed trackers.

## 7. Communication rules

- Use the handoff format in `13-agent-communication.md`.
- Report blockers early; never silently change scope.
- Ask when ambiguous; never invent requirements.
- Write decisions and lessons to `14-project-memory.md`.

## 8. Memory rules

- Read `14-project-memory.md` at the start of every session and phase; start from the last session handoff.
- Append a handoff before ending a session, even if the phase is unfinished.
- Record ADRs, lessons, known issues, constraints, and open questions with IDs, dates, owners, and evidence.
- Append-only: never delete accepted decisions or lessons; mark `Superseded`/`Retired` and archive with a date.
- Never store secrets, tokens, credentials, PII, or customer data in memory.
- Review and archive memory at the end of every phase and before Gate 2 (`VR-12`).

## 9. Definition of Done

- [ ] Acceptance criteria pass
- [ ] Tests pass and new tests added
- [ ] Code-efficiency check passed: reuse first, no dead or duplicated code or speculative abstraction, size trigger reviewed, net diff size recorded
- [ ] Security checks for the phase pass
- [ ] For web UIs: touched pages pass web launch checks (`docs/checklists/web-launch.md`) with evidence, or `N/A — no web UI` is recorded
- [ ] Converge verdict is `Converged` (no open CRITICAL/HIGH/MEDIUM gaps)
- [ ] Memory updated with decisions, lessons, and a current session handoff
- [ ] Docs and trackers updated
- [ ] Evidence recorded
- [ ] Reporter summary delivered
- [ ] User informed and asked to proceed

## 10. Stop and escalate when

- The staged user verification sign-off in `docs/00-index.md` §2.3 is missing, Pending, or Changes requested
- The pre-execution checklist is incomplete or `G1-14` is not confirmed
- An unresolved `[NEEDS CLARIFICATION]` marker affects a critical requirement
- A request falls outside the approved scope (§1.1)
- A destructive or irreversible action is required
- Production access or credentials are needed
- A requirement is ambiguous or missing
- A gate fails (including failing applicable web launch items `WR-01`)
- A third-party tool or skill must be installed
- Cost, time, or scope exceeds the agreed plan

<!-- project-blueprint: v1.14.0 -->
