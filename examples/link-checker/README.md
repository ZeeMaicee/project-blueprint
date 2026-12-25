# Link Checker

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

Before Stage 4 sign-off, before coding, and before Gate 2, run the full validator and digest without `--stage` plus the manual consistency review. Repeat after relevant changes. Resolve all errors and open CRITICAL/HIGH findings.

After Stage 4 approval, prepare the PRE checklist and §2.5 evidence for the active phase. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare`. On `PREPARED`, obtain the user's G1-14 confirmation, record PRE sign-off, §2.5 and §2.6, then record Gate 1 as Passed with dated G1-12 report evidence. Require `READY` from `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` before coding.

Hard rules, mandatory security controls, required approvals and applicable gate checks cannot be waived. Only residual risks outside those requirements may be accepted by the user in writing with an owner and expiry.

Link Checker is an offline command-line tool that scans Markdown files for broken relative links, missing target files, and missing heading anchors. It serves docs maintainers and contributors who want precise file-and-line findings before publishing.

## Start here

1. Open `docs/00-index.md` — confirm `Project mode` and `Output language`, then read the current stage and gates.
2. Complete Stage 1 first (`docs/01-brd.md`, `docs/02-prd.md`) and get sign-off in `docs/00-index.md` §2.3 before any later stage.
3. Before coding, complete `docs/checklists/pre-execution.md`, confirm `G1-14` in `docs/00-index.md` §2.5, and require `preflight.sh` to return `READY`.

## Quick start

| Step | Command |
|---|---|
| Install | `python -m pip install -e .` |
| Run development | `python -m linkchecker docs` |
| Run tests | `python -m unittest discover -s tests` |

## Documentation

| Document | Purpose |
|---|---|
| `docs/00-index.md` | Brief, project mode, output language, scope boundaries (§1.1), trackers, gates |
| `docs/01-brd.md` … `docs/14-drp.md` | Project documents (Lean mode skips some; documents marked `N/A` were not generated) |
| `docs/checklists/requirements.md` | Reviewer-owned requirements-quality checklist |
| `docs/checklists/pre-execution.md` | Execution-readiness checklist before the first line of code (`G1-14`) |
| `docs/checklists/web-launch.md` | Web launch checklist for projects with a web UI (`WR-01`; mark `N/A` otherwise) |
| `docs/design/` | Optional existing-design references (mockups, screenshots, tokens, brand guide) |
| `docs/agents/` | Vibe coding pack: agent roles, workflow, standards, project memory |
| `docs/phases/` | Phase plan and progress |

Start with `docs/00-index.md`, then `docs/agents/00-project-rules.md` and `docs/agents/15-workflow.md`. The project mode (Full blueprint, Lean mode, or Custom subset) is recorded in `docs/00-index.md`; Lean mode ships the core agent pack and marks skipped documents `N/A` in the tracker.

## Review before implementation

You verify the documents in **four ordered stages** (see `docs/00-index.md` §2.1–§2.3). The AI must not fill a later stage until you approve the previous one, and you should never be asked to review all 14 documents at once.

| Stage | Documents to review | Why you must verify them |
|---|---|---|
| 1 — Business scope | `docs/00-index.md` (brief, tech stack, scope contract §1.1), `docs/01-brd.md`, `docs/02-prd.md` | Scope, constraints, and business truth; derived documents are not filled until you approve this stage |
| 2 — Requirements & architecture | `docs/03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Requirements, architecture, data model, API contract, design sources, and security/privacy needs derived from the approved scope |
| 3 — Quality & delivery | `docs/10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Technical design, test expectations, release/rollback, operations, RTO/RPO, backup and restore procedure |
| 4 — Execution pack | Core agent pack (`docs/agents/00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`), `AGENTS.md`, the phase plan (`docs/phases/phase-*.md`), and `docs/checklists/requirements.md` | Agent rules, workflow, phase order, traceable tasks, acceptance criteria, security checks, and requirements quality (`G1-13`) |

Follow §2.2 of `docs/00-index.md`. Re-confirm changed documents in §2.3 before their related work. Check `05-hld.md` and `06-lld.md` before implementation, `09-uiux-spec.md` before UI work, `10-tdd.md` before technical coding, `11-test-plan.md` before QA, and `12-deployment-plan.md` and `13-operations-runbook.md` before Gate 2. Confirm `docs/checklists/web-launch.md` at Gate 2 for web UIs. Skip only valid `N/A` rows.

The verification coverage map in `docs/00-index.md` §2.6 lists every generated file and who verifies it (user, agent, or validator). Every `[ASSUMPTION]` and key decision is listed in §2.4 Decisions to confirm and must be initialed by you; run `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` from the skill to print all markers for the current stage before sign-off.

Before each stage sign-off, clarify must resolve critical markers and the scoped validator must pass (`bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"`; no unresolved placeholders or errors). Before Stage 4 approval, the full consistency check must have zero open CRITICAL/HIGH findings, and you review the requirements-quality checklist `docs/checklists/requirements.md`. Record approvals in `docs/00-index.md` §2.3 and decisions/waivers in §2.4. Deterministic scans cover blueprint-managed Markdown (`docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker), so repo-owned files such as `CHANGELOG.md` and `vendor/` are not flagged; use `.blueprintignore` or `--exclude` for legacy files under `docs/`, and `--include` to scan an extra file explicitly.

Before the first line of code, the agent completes `docs/checklists/pre-execution.md` with evidence, you confirm execution readiness (`docs/00-index.md` §2.5, `G1-14`), and `scripts/preflight.sh` passes. Scope boundaries in `docs/00-index.md` §1.1 define what agents may touch; out-of-scope work needs a `CR-xx` change request approved by you.

## Tech stack

| Layer | Choice |
|---|---|
| Frontend | None — CLI text output |
| Backend | Python 3.11, standard library only |
| Database | None — in-memory model, optional JSON report |
| Hosting | PyPI package + GitHub Releases |
| Auth | No application login; OIDC trusted publishing for releases |

## Security

- Never commit `.env` or secrets. Use `.env.example` and a secret manager.
- MFA for privileged accounts; production and backup access are separate.
- Backups follow 3-2-1-1-0 with restore drills (0 errors).
- No deploy without Gate 2; no done without Gate 3.

## Agent instructions

See `AGENTS.md` and `docs/agents/00-project-rules.md`. Code is written as the smallest readable change: reuse existing code and the standard library first, no speculative abstractions, dead code, or bloated diffs (`AGENTS.md` → Code efficiency).

## License

MIT

<!-- project-blueprint:scaffold -->

<!-- project-blueprint: v1.14.0 -->
