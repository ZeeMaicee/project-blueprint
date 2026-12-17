# Changelog

All notable changes to this project are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-17

### Added

- **Clarify workflow** (`references/clarify.md`): marker semantics (`[Fill]`, `[NEEDS CLARIFICATION]`, `[ASSUMPTION]`, `[WAIVED]`), 10-category ambiguity scan, and at most 5 targeted questions per run.
- **Consistency check** (`references/consistency-check.md`) and **`scripts/validate-docs.sh`**: deterministic checks for required files, unresolved placeholders, code fences, required Mermaid/hard-rule anchors, relative Markdown links, and `.env` hygiene; manual read-only analysis report with stable IDs, severities, coverage and metrics.
- **Converge check** (`references/converge.md`): read-only docs ↔ code ↔ tests gap assessment with append-only `CT-xx` tasks and a `Converged` / `Not converged` verdict.
- **Requirements-quality checklist** (`references/checklists/requirements.md`), scaffolded to `docs/checklists/requirements.md` as a reviewer-owned artifact.
- **Traceable phase task format** in `references/phase-planning.md`: `T-001 [P] [FR-xx] [path] ...`, trace tags, tests-first order, checkpoints per group, MVP-first slices, handoff template.
- New gate items: `G1-12` (consistency check), `G1-13` (requirements checklist sign-off), `VR-11` (converge verdict before Gate 2).
- New waivers section `docs/00-index.md` §2.4 and marker/clarify rules across `SKILL.md`, agent pack templates, and generated `AGENTS.md`/`README.md`.
- Repository hygiene: CI workflow (shell syntax, ShellCheck, smoke tests, markdownlint), `tests/smoke.sh`, `.markdownlint-cli2.jsonc`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `README.id.md`, issue/PR templates, Dependabot for GitHub Actions.

### Changed

- `SKILL.md` workflow: new Phase 2.5 (Clarify and consistency check); user verification moved after the phase plan and tied to Gate 1; Phase 4 requires converge before a phase is Done; Phase 5 includes `VR-11`.
- `references/security-gates.md`, `references/phase-planning.md`, `references/vibe-coding/00-project-rules.md`, `03-orchestrator.md`, `04-planner-agent.md`, `15-workflow.md`, and scaffold `AGENTS.md`/`README.md` updated to match the new gates and task format.

## [1.0.0] - 2026-12-17

### Added

- Initial public release: portable `SKILL.md` skill with 6-phase workflow (Discovery → Scaffold → Fill documents → Phase plan → Execution → Pre-deploy gate → Post-deploy gate).
- 15 project document templates (`00-index.md` … `14-drp.md`) and 22 vibe coding pack templates (`docs/agents/README.md` and `00`–`20`).
- Interactive discovery question bank and tech stack confirmation; Round 4 opt-in for `ui-ux-pro-max` and `security-audit` integrations.
- Security baseline and gates: 3-2-1-1-0 backups, separate production/backup access, MFA, service vs user accounts, secrets hygiene, 3NF/BCNF, STRIDE.
- User verification checklist and blocking sign-off before coding (`G1-11`, `VR-10`).
- `scripts/scaffold.sh` generator and LICENSE (MIT, Ziaro Massyahid).
