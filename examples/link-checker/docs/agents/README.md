# Vibe Coding Pack — Agent Index (Lean mode)

This folder contains the core agent documents for Link Checker. Lean mode ships the working core of the pack: every security gate, user-verification step, and scope rule still applies. The full role, communication, and standards files are added when the project upgrades to the Full blueprint through a `CR-xx` change request.

Lean retains `docs/13-operations-runbook.md`. Only 05, 06 and 10 are omitted by default. For 08 without an API or 09 without a UI, update §2.3, §2.6 and §3 together. Follow `AGENTS.md` for the skill paths and readiness checks.

## Reading order

1. `docs/00-index.md` §1.1 (scope boundaries) and §2.1–§2.3 (the four staged user verification checkpoints the user signs off in order before coding)
2. `00-project-rules.md` — non-negotiable rules for all agents (includes the user verification gate, scope rules, and memory rules)
3. `14-project-memory.md` — read the last session handoff, open questions, and relevant ADRs
4. `15-workflow.md` — the end-to-end loop and gates
5. `20-roadmap.md` — milestones and phase mapping
6. `03-orchestrator.md` — coordination and gates
7. `04-planner-agent.md` — phases and tasks
8. `12-reporter-agent.md` — status reports

## Document map

| File | Purpose | Canonical source |
|---|---|---|
| 00-project-rules.md | Rules for all agents | this pack |
| 03-orchestrator.md | Coordination and gates | this pack |
| 04-planner-agent.md | Phases and tasks | this pack |
| 12-reporter-agent.md | Status reports | this pack |
| 14-project-memory.md | ADRs, lessons, constraints, session handoffs, archive | this pack |
| 15-workflow.md | End-to-end workflow | this pack |
| 20-roadmap.md | Milestones and phases | tracker/phases |

## Status tracker

| # | Document | Status | Owner | Updated |
|---|---|---|---|---|
| 00 | Project rules | Approved | Orchestrator | 2026-12-14 |
| 03 | Orchestrator | Approved | Orchestrator | 2026-12-14 |
| 04 | Planner agent | Approved | Planner | 2026-12-14 |
| 12 | Reporter agent | Approved | Reporter | 2026-12-14 |
| 14 | Project memory | Approved | All | 2026-12-14 |
| 15 | Workflow | Approved | Orchestrator | 2026-12-14 |
| 20 | Roadmap | Approved | Planner | 2026-12-14 |

Status values: `Draft`, `In review`, `Approved`, `Outdated`.

## Rules

- Keep this pack consistent with the project documents generated in Lean mode.
- Do not duplicate content that already has a canonical document; link to it.
- Update the status tracker after every phase.
- No coding until all four stages in `docs/00-index.md` §2.3 are Approved (one stage at a time; never all 14 documents at once), §2.4 Decisions to confirm are initialed, §2.6 has no unexplained `Pending` rows, Gate 1 passes, `docs/checklists/pre-execution.md` is complete, and `G1-14` is confirmed. Use `bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"` and `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` before each stage sign-off.
- Work only inside the scope contract (`docs/00-index.md` §1.1); out-of-scope work becomes a `CR-xx` change request.
- Read memory before each session/phase and append a session handoff (`SH-xx`) before ending; append-only, evidence-linked, no secrets or PII.
- Does not repeat: the user confirms every `[ASSUMPTION]` and key decision in `docs/00-index.md` §2.4 Decisions to confirm, the verification coverage map (§2.6) shows who verifies each generated file, and `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` lists the markers still waiting for review in the current stage. Deterministic scans cover blueprint-managed Markdown only (`docs/` plus scaffold-marked root `README.md`/`AGENTS.md`); `.blueprintignore`/`--exclude` skip legacy files and `--include` adds an extra file.
- Resolve critical unknowns with `[NEEDS CLARIFICATION: ...]`; never guess. Before marking a phase Done, run the converge check (`docs/agents/03-orchestrator.md`).

<!-- project-blueprint: v1.14.0 -->
