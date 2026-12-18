# {{PROJECT_NAME}}

[Fill: one-paragraph description of what this project is and who it serves.]

## Quick start

```sh
# Install
[Fill]

# Run development
[Fill]

# Run tests
[Fill]
```

## Documentation

| Document | Purpose |
|---|---|
| `docs/00-index.md` | Brief, project mode, scope boundaries (§1.1), trackers, gates |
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

Before implementation phases: `docs/05-hld.md` and `docs/06-lld.md`. Before UI phases: `docs/09-uiux-spec.md` (including existing design sources in §9, if any). Before QA: `docs/11-test-plan.md`. Before deploy: `docs/12-deployment-plan.md` and `docs/13-operations-runbook.md`, plus the web launch checklist `docs/checklists/web-launch.md` for projects with a web UI (it covers real-phone mobile checks, links, 404, contrast, forms, privacy policy, titles/meta/OG/favicon, robots.txt/sitemap, analytics, and cross-browser testing). Re-confirm any of these if changed after their stage.

The verification coverage map in `docs/00-index.md` §2.6 lists every generated file and who verifies it (user, agent, or validator). Every `[ASSUMPTION]` and key decision is listed in §2.4 Decisions to confirm and must be initialed by you; run `scripts/review-digest.sh <project-dir> --stage <N>` from the skill to print all markers for the current stage before sign-off.

Before each stage sign-off, clarify must resolve critical markers and the scoped validator must pass (`scripts/validate-docs.sh <project-dir> --stage <N>`; no unresolved placeholders or errors). Before Stage 4 approval, the full consistency check must have zero open CRITICAL/HIGH findings, and you review the requirements-quality checklist `docs/checklists/requirements.md`. Record approvals in `docs/00-index.md` §2.3 and decisions/waivers in §2.4. Deterministic scans cover blueprint-managed Markdown (`docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker), so repo-owned files such as `CHANGELOG.md` and `vendor/` are not flagged; use `.blueprintignore` or `--exclude` for legacy files under `docs/`, and `--include` to scan an extra file explicitly.

Before the first line of code, the agent completes `docs/checklists/pre-execution.md` with evidence, you confirm execution readiness (`docs/00-index.md` §2.5, `G1-14`), and `scripts/preflight.sh` passes. Scope boundaries in `docs/00-index.md` §1.1 define what agents may touch; out-of-scope work needs a `CR-xx` change request approved by you.

## Tech stack

| Layer | Choice |
|---|---|
| Frontend | [Fill] |
| Backend | [Fill] |
| Database | [Fill] |
| Hosting | [Fill] |
| Auth | [Fill] |

## Security

- Never commit `.env` or secrets. Use `.env.example` and a secret manager.
- MFA for privileged accounts; production and backup access are separate.
- Backups follow 3-2-1-1-0 with restore drills (0 errors).
- No deploy without Gate 2; no done without Gate 3.

## Agent instructions

See `AGENTS.md` and `docs/agents/00-project-rules.md`.

## License

[Fill: license or "Private — all rights reserved".]

<!-- project-blueprint:scaffold -->
