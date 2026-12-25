# AGENTS.md — Link Checker

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

Before Stage 4 sign-off, before coding, and before Gate 2, run the full validator and digest without `--stage` plus the manual consistency review. Repeat after relevant changes. Resolve all errors and open CRITICAL/HIGH findings.

After Stage 4 approval, prepare the PRE checklist and §2.5 evidence for the active phase. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare`. On `PREPARED`, obtain the user's G1-14 confirmation, record PRE sign-off, §2.5 and §2.6, then record Gate 1 as Passed with dated G1-12 report evidence. Require `READY` from `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` before coding.

Hard rules, mandatory security controls, required approvals and applicable gate checks cannot be waived. Only residual risks outside those requirements may be accepted by the user in writing with an owner and expiry.

Instructions for AI coding agents working on this repository. Read this first.

## Session start

At the start of every session:

1. Read `docs/00-index.md` — scope boundaries (§1.1), stage sign-offs (§2.3), decisions to confirm (§2.4), coverage map (§2.6), and the next pending stage or gate.
2. Read `docs/agents/14-project-memory.md` — last session handoff, open questions, and relevant ADRs.
3. Check the active phase file in `docs/phases/` if one exists.
4. Tell the user where the project stands and the one next action, in the recorded `Output language`.

## Project overview

Link Checker is an offline Python 3.11 CLI that scans Markdown files for broken relative links, missing files, and missing heading anchors. It serves docs maintainers and contributors. Implementation phases 01 and 02 are complete; release (Gate 2) is pending.

## Source of truth

All planning and design documents live in `docs/`. Read applicable files in order before coding. Skip only valid N/A entries in §3.

1. `docs/00-index.md` — brief, scope boundaries (§1.1), trackers, gates
2. `docs/agents/14-project-memory.md` — last handoff, open questions, relevant ADRs
3. `docs/01-brd.md` → `docs/14-drp.md` — documents required by the selected mode
4. `docs/agents/00-project-rules.md` — rules for every agent
5. `docs/agents/15-workflow.md` — the execution loop and gates
6. `docs/agents/20-roadmap.md` — milestones and phase mapping
7. `docs/phases/` — the active phase and its acceptance criteria
8. `docs/checklists/` — requirements quality, pre-execution readiness, and (for web UIs) web launch checks
9. `docs/design/` — existing design references (mockups, screenshots, tokens, brand guide), when present

Write user-facing messages, document prose, reports, and summaries in the `Output language` recorded in `docs/00-index.md` (`Bahasa Indonesia` or `English`). Keep canonical English headings, table headers, field labels, status values, markers, IDs, document codes, filenames, and script output unchanged.

If code and docs disagree, stop and ask the user which one is correct. Do not silently pick one.

Existing screen designs, design systems, brand guidelines, architecture documents, and untouched code paths recorded in `docs/00-index.md` §1.1 are source of truth references. Read and follow them; do not redesign, replace, or rewrite them from scratch without explicit user approval.

## Scope boundaries

The agent-facing scope contract is `docs/00-index.md` §1.1. Read it before editing anything.

- Only edit paths listed as allowed. Treat everything else as read-only.
- Do not add dependencies, services, data stores, or paid resources without explicit user approval.
- Do not access production, run destructive database commands, force-push, or change infrastructure outside the active phase.
- Do not change documents to match code, and do not weaken tests, acceptance criteria, or security checks to make work pass.
- Out-of-scope work stops the phase. Record a `CR-xx` in the phase file (or `docs/00-index.md` §8), assess impact, and ask the user before implementing.
- Never store secrets, tokens, credentials, or personal data in the repository, memory, or logs.

## Before you write code

No Phase 4 work starts until all four staged sign-offs in `docs/00-index.md` §2.3 are Approved and:

1. `docs/checklists/pre-execution.md` is complete with evidence and confirmed by the user (`docs/00-index.md` §2.5, `G1-14`).
2. The verification coverage map (`docs/00-index.md` §2.6) has no unexplained `Pending` rows, and `docs/00-index.md` §2.4 Decisions to confirm are initialed by the user.
3. The active phase passes the Definition of Ready in `docs/agents/04-planner-agent.md` / `references/phase-planning.md`.
4. Final preflight for the active phase returns `READY`.
5. You have read the last session handoff in `docs/agents/14-project-memory.md`.

Before ending any session, append a session handoff to `docs/agents/14-project-memory.md`, even if the phase is unfinished.

## Code efficiency

Write the smallest readable code that solves the task. Bloated, generic "AI-looking" code is a defect.

- Search the repository and the standard library/framework/existing dependencies first; reuse or extend instead of creating near-duplicates.
- Prefer editing an existing file over adding a wrapper, layer, helper file, or config flag for a single caller. No speculative code, placeholder stubs, dead code, unused dependencies, or `utils` grab-bags.
- Keep functions short and flat; pick the simplest data structure and algorithm; avoid N+1 queries and needless loops, copies, or derived state.
- Comments explain non-obvious *why* only: no narration, banners, or commented-out code. No boilerplate that hides errors; validate once at the boundary.
- Match existing repo idioms, names, and formatting; do not reformat or rewrite unrelated working code. Remove unused code in the same change.
- Size trigger: a new file over ~200 lines, a function over ~50 lines, or ~150+ net new lines means stop and simplify unless the task evidence records why the size is required. Report the net diff size when marking a task Done.
- Concise is not cryptic. Never drop input validation, error handling, types, accessibility, security checks, or tests to save lines. See `docs/agents/17-coding-standard.md` §3.1 when the full pack is installed.

## Vibe coding pack

`docs/agents/` defines the agent roles, project memory, workflow, and roadmap that apply to this project. Start with `00-project-rules.md` and follow the loop in `15-workflow.md`; `docs/agents/README.md` lists the files included in this project's mode (Lean mode ships the core pack; the full pack adds roles, communication, and standards documents).

## User verification (staged sign-off)

The user verifies documents in four ordered stages recorded in `docs/00-index.md` §2.1–§2.3. Fill derived documents only after the preceding stage is Approved. Present one stage at a time.

| Stage | Documents | Unlocks |
|---|---|---|
| 1 — Business scope | `docs/00-index.md` (project brief + scope contract §1.1), `docs/01-brd.md`, `docs/02-prd.md` | Filling derived documents (Stage 2+) |
| 2 — Requirements & architecture | `docs/03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Filling delivery documents (Stage 3) |
| 3 — Quality & delivery | `docs/10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Phase plan and execution pack (Stage 4) |
| 4 — Execution pack | core agent pack (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`), `AGENTS.md`, the phase plan (`docs/phases/phase-*.md`), and `docs/checklists/requirements.md` | Coding (Phase 4) |

- Fill and present **Stage 1 only** after discovery; wait for the user's explicit approval recorded in §2.3 before filling any derived document. Then fill Stages 2 and 3 in order, stopping for sign-off after each stage. Stage 4 closes the verification after the phase plan and agent pack are ready; run the scoped checks (`bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"`, `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"`) before each stage sign-off.
- Do not start coding (Phase 4) until all four stages are Approved in §2.3, every assumption/key decision in §2.4 Decisions to confirm is initialed, the §2.6 verification coverage map has no unexplained `Pending` rows, the consistency check is clean (zero open CRITICAL/HIGH findings), and execution readiness is confirmed (`docs/00-index.md` §2.5, `G1-14`).
- Follow §2.2 of `docs/00-index.md`. Re-confirm changed documents in §2.3 before their related work. Check `05-hld.md` and `06-lld.md` before implementation, `09-uiux-spec.md` before UI work, `10-tdd.md` before technical coding, `11-test-plan.md` before QA, and `12-deployment-plan.md` and `13-operations-runbook.md` before Gate 2. Confirm `docs/checklists/web-launch.md` at Gate 2 for web UIs. Skip only valid `N/A` rows.
- If a later stage changes an earlier document, update it and re-confirm its sign-off before coding.
- If the user requests changes, update the documents, re-run clarify and the consistency check, update the coverage map and Decisions to confirm, and re-confirm.
- Never assume approval; wait for the user's explicit confirmation.

## Document markers

- Replace every template placeholder while filling the documents.
- Never guess a critical requirement (auth, sensitive data, money, compliance, retention, backup/DR): write `[NEEDS CLARIFICATION: <question>]` and ask the user.
- Mark non-critical defaults as `[ASSUMPTION: <statement>]`, list every one in `docs/00-index.md` §2.4 Decisions to confirm, and get the user's initials before that stage is approved. Use `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` (when available) to list them for the current stage.
- Eligible residual exceptions are rewritten as `[WAIVED: ...]` and recorded in `docs/00-index.md` §2.4.
- Deterministic scans cover blueprint-managed Markdown (`docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker), not repo-owned files such as `CHANGELOG.md` or `vendor/`. Use `.blueprintignore` or `--exclude` for legacy files under `docs/`, and `--include` to scan an extra file explicitly.

## Workflow rules

- Execute **one phase at a time**, in order. Start only when the previous phase is Done.
- Before coding: run the preflight, read the active phase file and its acceptance criteria, and read the last memory handoff. Tasks use the traceable format `T-001 [P] [FR-xx] [path] ...`; tests first; P1/MVP slices first.
- After coding: run tests, record evidence (including `docs/checklists/web-launch.md` rows for web UI changes), update the phase file and `docs/00-index.md`.
- Before marking a phase Done, run the converge check: append remaining gaps as `CT-xx` tasks (append-only) until the verdict is `Converged`.
- Before ending a session: append a session handoff (`SH-xx`) and update decisions, lessons, issues, and open questions in project memory.
- Do not mark work done without passing acceptance criteria, security checks, the converge check (web launch checks for web UIs), and a current memory handoff.
- Ask before expanding scope.

## Web UI launch rules (when this project has a web UI)

- One primary goal and one specific primary CTA per page (`docs/09-uiux-spec.md` §4); no generic "Mulai" / "Pelajari Lagi" labels.
- Test mobile on a real phone: menus not clipped, touch targets ≥ 44×44 px, no horizontal scroll, text readable; record device and browser versions.
- Keep contrast WCAG 2.2 AA (no light-gray text on white), give informative images functional alt text, and make the 404 page helpful (home, search if available, contact/CTA).
- Contact channel in header, footer, and near the primary CTA; use only real social proof with recorded sources.
- Forms: minimal fields, required markers, visible labels, specific error messages, and a confirmation with response time + next step; link the privacy policy near forms.
- Every page has a unique `<Page> | <Brand>` title, meta description, Open Graph image where public, and favicon.
- Staging sends `noindex`; production does not block important pages; sitemap lists only indexable URLs and is submitted to Search Console.
- Analytics live before launch, tracking CTA/form conversion events, consistent with the privacy policy and consent.
- Before deploy, complete `docs/checklists/web-launch.md` with evidence (`WL-01`–`WL-20`, `WR-01`); failing applicable items block deployment. Mark `N/A — no web UI` only for projects without a browser UI.

## Security rules (non-negotiable)

- Never commit `.env` or secrets. Use `.env.example` and a secret manager.
- MFA for privileged accounts; service and user accounts stay separate.
- Least privilege for every role and service account.
- No deploy without Gate 2 in `docs/12-deployment-plan.md` / `references/security-gates.md`.
- Backups follow 3-2-1-1-0; restore drills must pass with 0 errors.
- Keep the database at 3NF/BCNF; document any denormalization.
- Log security-relevant events; never log secrets or PII.

## Commands

| Task | Command |
|---|---|
| Install | `python -m pip install -e .` |
| Dev server | Not applicable — CLI (`python -m linkchecker docs`) |
| Test | `python -m unittest discover -s tests` |
| Lint / typecheck | `python -m compileall src tests` |
| Build | `python -m build` |
| Deploy | Tag `vX.Y.Z`; GitHub `release` workflow publishes to PyPI via OIDC (Gate 2) |

## Conventions

- Language / stack: Python 3.11, standard library only
- Code style and formatter: PEP 8, 4-space indent, no external formatter required
- Commit messages: imperative mood, prefix `phase-01:` or `phase-02:`
- Branch strategy: short-lived feature branches, squash merge to `master`
- PR rules: tests and self-scan pass; one maintainer review; no new runtime dependencies

## Do not

- Do not edit `docs/00-index.md` history rows; append new ones.
- Do not delete documentation to "clean up".
- Do not run destructive database commands without a verified backup.
- Do not write code outside the scope contract or start Phase 4 without `G1-14`.
- Do not redesign or replace an existing design, design system, or brand, or rewrite existing code from scratch, without explicit user approval.
- Do not deploy a web UI while applicable `docs/checklists/web-launch.md` items fail (`WR-01`).
- Do not store secrets, tokens, credentials, PII, or customer data in project memory.

<!-- project-blueprint:scaffold -->

<!-- project-blueprint: v1.14.0 -->
