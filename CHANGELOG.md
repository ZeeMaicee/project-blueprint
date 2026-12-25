# Changelog

All notable changes to this project are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.13.0] - 2026-12-25

### Added

- **Code-efficiency default** — new hard rule 17 in `SKILL.md` and a "Code efficiency" section in every generated `AGENTS.md` and `README.md`: the executing agent writes the smallest readable code that solves the task, reuses existing code and the standard library first, prefers the smallest diff in existing files, and avoids speculative abstractions, pass-through wrappers, one-caller helpers, generic `utils` grab-bags, dead code, unused dependencies, and narrating comments or banners.
- **Size trigger and evidence** — a change of roughly 150+ net new lines, a new file over ~200 lines, or a function over ~50 lines requires the agent to stop and simplify, or record in task evidence why the size is required; the net diff size is reported in phase evidence and the reporter summary. Concise never overrides validation, error handling, typing, accessibility, security, or tests.
- **Role and gate coverage** — `17-coding-standard.md` §3.1 (efficient code standard), `00-project-rules.md` §6 and Definition of Done, backend/frontend/QA agents, planner and architect agents, `03-orchestrator.md`, `12-reporter-agent.md`, `15-workflow.md`, `18-testing-standard.md`, and the converge check (`references/converge.md`) now flag duplication, dead code, unused dependencies, and speculative abstractions instead of leaving them as later cleanup. README (EN/ID), quick start (EN/ID), glossary, and `site/llms.txt` document the behavior.

## [1.12.0] - 2026-12-25

### Added

- **Closeout preflight** — `scripts/preflight.sh <project-dir> --closeout` verifies the finished project after the last phase: every `docs/00-index.md` §4 row and phase file is `Done` with valid Started/Completed dates and evidence, phase numbers are contiguous, every task/acceptance item/security check is checked, no open convergence task remains, verification evidence is complete, the latest session handoff covers the last completed phase, and local web-launch coverage is recorded (not `Not yet due`) or marked `N/A — no web UI`. It returns `CLOSEOUT READY` and never passes Gate 2 or Gate 3.
- **Git guidance** — `scripts/scaffold.sh` prints a `git init` step for new projects, and README, quick start, glossary, and `site/llms.txt` explain that projects should be a Git repository before the first edit so tracked-secret checks and CI work.

### Changed

- `validate-docs.sh` (shared `scripts/lib/scan_docs.pl`) now validates exact canonical status tokens in `docs/00-index.md` §2.6 coverage rows, §4 phase tracker rows, and §5 security gate rows, rejecting decorated or translated values such as `Agent-checked — local evidence` or `Selesai` at sign-off instead of only at the blocking preflight run.
- `scripts/preflight.sh` (`scripts/lib/preflight_checks.pl`) accepts `--closeout` (mutually exclusive with `--prepare` and `--phase`); `--help`, README, quick start, glossary, `SKILL.md`, and `site/llms.txt` document it.

### Fixed

- Regression coverage grows from 239 to 252 assertions: negative tests for non-canonical §2.6/§4/§5 status tokens and closeout checks for unfinished phases, stale handoff, unchecked tasks/criteria, open convergence tasks, planned evidence, web launch not yet due, tracker mismatch, and untracked phase files.

## [1.11.0] - 2026-12-24

### Added

- **Quick start guides** (`QUICKSTART.md`, `QUICKSTART.id.md`): a five-minute path from install to the first blueprint, plus what happens next, choose-your-path, everyday commands, and troubleshooting, in English and Bahasa Indonesia.
- **Plain-language glossary** (`references/glossary.md`): maps modes, all 15 project documents, the 21-document agent pack, markers, statuses, IDs (`G1-*`, `VR-*`, `WR-01`, `PD-*`, `PRE-xxx`, `CHK-xxx`, `CR-xx`, `CT-xx`, `SH-xx`), scripts, and suggested user-facing phrasing.
- **`scripts/doctor.sh`**: checks required tools (`bash`, `perl`, `git`), skill files, script and Perl helper syntax, template and checklist counts, scaffold files, and the slash command. With a project path it also reports project mode, output language, and `validate-docs.sh` status. Ends with `Result: OK`, or `Result: FAIL` with exit code 1.
- Landing-site FAQ entries (EN and ID, visible `<details>` and `FAQPage` JSON-LD kept in sync) for checking the installation and where beginners should start; `site/llms.txt` links to the quick start, glossary, and slash command.

### Changed

- `SKILL.md` adds a "Start here" orientation with a request-to-phase routing table, glossary-first plain-language explanations, and doctor guidance.
- `commands/project-blueprint.md` routes existing projects to `docs/00-index.md` and project memory first, starts new requests at Phase 0, and sets the reply-language behavior until Q0.2 is answered.
- `README.md` and `README.id.md` add start-here, choose-your-path, check-your-installation, command cheat sheet, glossary, and troubleshooting sections; `CONTRIBUTING.md` documents `doctor.sh`.
- Generated scaffold `README.md` adds "Start here" and `AGENTS.md` adds "Session start", so users and agents immediately see reading order and the next checkpoint.
- `tests/smoke.sh` covers the new docs, doctor install/project/failure paths, command routing, scaffold start sections, and site FAQ entries.

## [1.10.0] - 2026-12-24

### Added

- **Slash command `/project-blueprint`.** `commands/project-blueprint.md` is a portable Markdown command (YAML `description`, no shell template) that loads the skill and forwards the user's request as `$ARGUMENTS`. Install it in `~/.config/opencode/commands/` (or `.opencode/commands/`) for OpenCode, or `~/.claude/commands/` for Claude Code; natural-language prompts keep working.
- **Q0.2 output-language question.** Discovery Round 0 now asks the project mode and output language together: `Bahasa Indonesia` or `English` (header `Language`, no recommended option, never answered by `default`). The answer is recorded as `Output language` in `docs/00-index.md` and drives the remaining questions, document prose, reports, and summaries, while canonical English headings, table headers, field labels, status values, markers, IDs, document codes, filenames, and deterministic script output stay unchanged.
- **Language validation.** `validate-docs.sh` and `preflight.sh` reject a missing, ambiguous, or invalid `Output language` row (`Bahasa Indonesia` or `English`); the validator also prints the detected language.
- Regression coverage grows from 220 to 239 assertions: command packaging, README/landing/`llms.txt` documentation, template and Q0.2 no-default checks, invalid and Indonesian language-row fixtures, and question-bank mutation cases for a recommended language option and wrong option labels.

### Changed

- `SKILL.md`, `references/discovery.md`, `references/question-tools.md`, `references/document-templates/00-index.md`, generated `AGENTS.md`, `00-project-rules.md`, reporter/communication agents, README EN/ID, landing-site FAQ (EN/ID), and `site/llms.txt` document Q0.2 and the slash command; the default fast path excludes Round 4 and Q0.2.
- `scripts/smoke.sh` fills the new template row in its staged and full fixtures and checks the command file, install instructions, and both language options.

## [1.9.0] - 2026-12-18

This release addresses all 21 findings in [issue #2](https://github.com/ZeeMaicee/project-blueprint/issues/2).

### Added

- Run `preflight.sh --prepare` after Stage 4 approval to check the active phase and evidence before asking for G1-14 confirmation. Only the final run can return `READY`.
- Add 220 regression assertions covering Full, Lean and Custom projects, all four stages, negative cases and bilingual site checks.

### Changed

- Lean retains the operations runbook. Lean and Custom allow only documented omissions. Scaffolding detects conflicting modes on reruns.
- Record approvals in the index and defer launch and restore results until due. Recheck consistency before Stage 4 approval, coding and Gate 2.
- Ask for the deployment provider and region. Require explicit permission for each optional integration and preserve machine-readable labels during translation.
- Require CI before GitHub Pages deployment. Validate HTML, XML, language links and the visible FAQ against structured data.

### Fixed

- Block readiness on rejected or missing approvals, incomplete PRE or reviewer checklists, missing evidence, invalid phases and unfinished dependencies.
- Protect required files from exclusions. Apply checks cumulatively by stage, support recursive includes and reject empty CLI values.
- Share Markdown parsing across the validator and digest. Correct four placeholder variants, code delimiters, reference links and paths containing spaces.
- Resolve scripts from the installed skill directory, use portable skill metadata and correct the documented PRE count to 28.

### Security

- Prevent symlink traversal, report unreadable files and check Git worktrees, tracked secret paths, effective ignore rules and index failures.
- Require separate production and backup accounts. Mandatory controls cannot be waived. An unavailable enabled audit blocks deployment.

## [1.8.0] - 2026-12-18

### Added

- **Staged user sign-off (4 stages).** Documents are now filled, clarified, checked, and signed off one stage at a time instead of presenting all 14 documents at once: Stage 1 business scope (`00-index.md` brief + scope contract §1.1, `01-brd.md`, `02-prd.md`), Stage 2 requirements & architecture (`03-srs.md`–`09-uiux-spec.md`), Stage 3 quality & delivery (`10-tdd.md`–`14-drp.md`), and Stage 4 execution pack (core agent pack, `AGENTS.md`, phase plan, `docs/checklists/requirements.md`). `docs/00-index.md` §2.1–§2.3 now hold the staged checklist, mandatory-before-related-stage table, **Stage approvals** table, and **Document sign-off** table; §2.6 maps every file to `Stage 1 approval`…`Stage 4 approval`. No coding until all four stages are Approved, §2.4 Decisions to confirm are initialed, §2.6 has no unexplained `Pending` rows, consistency is clean, and `G1-14` is confirmed — every verify step and security gate remains mandatory.
- **Scoped Markdown scanning (`scripts/lib/BlueprintScan.pm`).** Shared scan scope for `scripts/validate-docs.sh` and `scripts/review-digest.sh`: by default only `docs/` (skipping `docs/design/*`, VCS dirs, `node_modules`, `vendor`, build/output dirs) plus root `README.md`/`AGENTS.md` while they carry the scaffold marker `<!-- project-blueprint:scaffold -->`. Repo-owned Markdown such as `CHANGELOG.md`, `vendor/`, and unsentineled root files no longer cause false positives on brownfield repositories.
- `--stage <1-4>` (cumulative blueprint documents through that sign-off stage), repeatable `--include <path>` (scan an extra project-relative file or directory, e.g. legacy Markdown outside `docs/` or `docs/design/*` deliberately), repeatable `--exclude <glob>`, and `.blueprintignore` at the project root for legacy Markdown under `docs/`. Excludes also win over explicit includes; missing/outside-project includes fail with exit code 2.
- `tests/smoke.sh`: staged sign-off checks (Stage 1 passes while later stages stay placeholders; Stage 2 and 4 digest scoping), brownfield false-positive cases (`CHANGELOG.md`, `vendor/`, `docs/design/`, unsentineled root `README.md`/`AGENTS.md`), sentinel-marked root scanning, `.blueprintignore`, `--exclude`, `--include`, invalid stage/scope arguments, and updated lean coverage-map rows.

### Changed

- `SKILL.md` hard rule 10 and Phase 2/2.5/3/4 now enforce staged fill and sign-off, per-stage clarify + `validate-docs.sh --stage <N>` / `review-digest.sh --stage <N>`, and the full consistency check before Stage 4 approval.
- `references/document-templates/00-index.md` §2 restructured for staged sign-off; banners on `01-brd.md`–`14-drp.md` point to the relevant stage in §2.3. `references/clarify.md`, `references/consistency-check.md`, `references/phase-planning.md`, `references/scope-guard.md`, `references/security-gates.md` (`G1-11`, `G1-14`), checklists (`CHK-013`–`CHK-015`, `PRE-010`), vibe-coding docs, and scaffold `README.md`/`AGENTS.md`/`agents-readme-lean.md` updated to match.
- `scripts/scaffold.sh` adds the `<!-- project-blueprint:scaffold -->` marker to generated root `README.md`/`AGENTS.md` and prints the staged next steps.
- CI syntax-checks `scripts/lib/BlueprintScan.pm` and shellchecks `scripts/review-digest.sh`. README EN/ID, landing-site FAQ and quality cards (EN/ID), and `site/llms.txt` document staged sign-off, scan scope, `.blueprintignore`, and the new flags.

### Fixed

- Brownfield validation and review digests no longer fail on legacy or repo-owned Markdown (changelogs, vendor docs, design mockups, root README/AGENTS of an existing repository) outside the blueprint-managed scope.
- Review digest and validator now share one scope implementation, so `--stage`, includes, excludes, and `.blueprintignore` behave identically in both tools.

## [1.7.0] - 2026-12-18

### Added

- **Verification coverage map** (`docs/00-index.md` §2.6): lists every generated file, who verifies it (`User`, `Agent`, `Validator`, or `N/A — lean mode`), and when. Lean scaffolds mark skipped documents/agent files `N/A — lean mode`.
- **Sign-off coverage expanded**: `00-index.md` (project brief + scope contract) and the phase plan now have sign-off rows; `05-hld.md` and `06-lld.md` are mandatory before implementation phases, `10-tdd.md` before coding / technical phases, and `13-operations-runbook.md` before deploy alongside `12-deployment-plan.md` (§2.2–§2.3, SKILL Phase 3, AGENTS.md, README, checklists).
- **Decisions to confirm** (`docs/00-index.md` §2.4): collects every `[ASSUMPTION]` and key decision in one table for explicit user initials; unconfirmed assumptions block sign-off. `[ASSUMPTION]` markers are removed from the "never checked" gap.
- **`scripts/review-digest.sh`**: prints every `[ASSUMPTION]`, `[NEEDS CLARIFICATION]`, and unresolved placeholder (`[Fill]`, `{{...}}`, `TODO`, `TBD`) across the project's Markdown files with file:line references. Wired into CI syntax checks, smoke tests, README, and SKILL.
- **Small-project Lean recommendation**: Round 0 now moves `Lean mode` first and marks it `(Recommended)` for clearly small or solo projects, so the documents generated are realistically read in full; Full blueprint stays recommended otherwise.
- `tests/smoke.sh` covers the review digest (clean project + injected markers), lean coverage-map rows, and the coverage-map validator anchor. README EN/ID, landing-site FAQ (EN/ID), and `site/llms.txt` updated.

### Changed

- `references/clarify.md`, `references/consistency-check.md`, `references/phase-planning.md`, `references/checklists/requirements.md` (`CHK-013`, `CHK-014`), `references/checklists/pre-execution.md` (`PRE-010`), and scaffold `AGENTS.md`/`README.md`/`agents-readme-lean.md` now require the coverage map, initialed decisions, and review digest before sign-off.
- `scripts/validate-docs.sh` checks the new `Decisions to confirm` and `2.6 Verification coverage map` anchors in `00-index.md`.

## [1.6.0] - 2026-12-17

### Added

- **Lean mode.** Discovery Round 0 (`Q0.1`, header `Mode`) asks how much documentation the project gets: `Full blueprint (Recommended)`, `Lean mode`, or `Custom subset`. Saying "lean mode" / "mode lean" in the initial request skips the question.
- `scripts/scaffold.sh --mode lean` (or `MODE=lean`) generates the core documents (`00-index`, `01-brd`, `02-prd`, `03-srs`, `04-sad`, `07-ddd`, `08-api-spec`, `09-uiux-spec`, `11-test-plan`, `12-deployment-plan`, `14-drp`) and core agent pack (`README`, `00-project-rules`, `03-orchestrator`, `04-planner-agent`, `12-reporter-agent`, `14-project-memory`, `15-workflow`, `20-roadmap`). Skipped docs `05-hld`, `06-lld`, `10-tdd`, and `13-operations-runbook` are marked `N/A` in the tracker and omitted from the lean agent index (`references/scaffold/agents-readme-lean.md`). Lean discovery skips Round 4 and 5A–5B and records their defaults. All checklists, user verification, and security gates stay mandatory.
- `scripts/validate-docs.sh` detects the project mode from `Project mode` in `00-index.md`, requires only the lean agent pack in Lean mode, and checks the `Project mode` record. `tests/smoke.sh` covers Round 0, lean scaffold output, invalid modes, lean validation and preflight, and lean core-document enforcement.
- README EN/ID sections "Project modes" / "Mode proyek" and "Language" / "Bahasa"; discovery notes that questions and documents follow the user's language.
- Landing site FAQ entries for lean mode and output language (EN + ID); `site/llms.txt` updated.

### Changed

- `SKILL.md`: mode selection in Phase 0, `--mode lean` in Phase 1, mode-aware Phase 2, and an explicit language/portability note.
- Scaffold templates (`00-index.md`, README, AGENTS.md) record the project mode, describe lean-mode omissions, and link the lean agent index in Lean mode.

## [1.5.0] - 2026-12-17

### Added

- **Existing-asset (brownfield) support.** Discovery Round 1C (`Q1.6`–`Q1.8`) asks explicitly about existing design or brand assets, existing documents or architecture, and existing code or a repository. None has a `(Recommended)` option, so the `default` fast path never guesses them.
- `docs/design/` (created with `.gitkeep` by `scripts/scaffold.sh`) for optional existing-design references, plus `Design source` and `Existing docs & code` rows in the `00-index.md` Project brief and read-only hints in the scope contract.
- As-is and source-of-truth sections: `04-sad.md` §1.1 (Current state as-is baseline), `09-uiux-spec.md` §9 (Design sources and wireframes) with source columns in §10–§10.2 and a logo row, and `11-test-plan.md` §1.1 (Existing test baseline).
- Existing design/brand rules: hard rule 16 (existing assets are source of truth), Phase 0/2 workflow instructions, the `ui-ux-pro-max` existing-design variant in Q4.1 (`No, skip` recommended), the override in `references/integrations.md`, phase-planning rule 13 and brownfield Phase 01 guidance, consistency-check pass D, checklist items `CHK-007` and `CHK-069`, and scaffold `AGENTS.md`/`README.md` guidance.
- `scripts/validate-docs.sh` anchors for the new records; `tests/smoke.sh` coverage for Round 1C, the anchors, `docs/design/`, and brownfield scaffold preservation.
- README EN/ID sections on existing design, docs, and code, plus matching landing-site content.

### Changed

- `SKILL.md` description, triggers, Phase 0–2 workflow, and output layout updated for existing design, architecture documents, and repositories.
- Discovery and question-tool fast-path notes now list existing assets among questions without a recommended default.
- `.github/workflows/pages.yml`: split the Pages workflow into separate build and deploy jobs so the artifact is always finalized before deployment starts.

## [1.4.4] - 2026-12-17

### Added

- Bilingual landing site under `site/`, deployed to GitHub Pages at <https://zeemaicee.github.io/project-blueprint/> — English and Indonesian pages, canonical URLs, `hreflang` alternates, Open Graph/Twitter metadata, a 1200×630 social image, `SoftwareSourceCode` + `FAQPage` JSON-LD, `robots.txt`, `sitemap.xml`, `llms.txt`, and a helpful 404 page.
- `.github/workflows/pages.yml` for GitHub Pages deployment and `tests/check-site.pl` for static SEO/asset checks; the checker also runs in `tests/smoke.sh` and CI.
- Website links in `README.md` and `README.id.md`, plus `site/` and `pages.yml` in the repo-structure sections.

### Changed

- CI syntax checks now cover both Perl test scripts.

## [1.4.3] - 2026-12-17

### Changed

- `references/discovery.md`, `references/question-tools.md`, `SKILL.md`: added explicit Indonesian phrases for the "default" fast path — opening hint example, per-round triggers (`default`, `rekomendasi`, `pakai rekomendasi`), and remaining-round triggers (`default untuk sisanya`, `pakai rekomendasi untuk sisanya`).
- `tests/smoke.sh`: checks the Indonesian fast-path phrases are documented in discovery, question-tools, and SKILL.md.

## [1.4.2] - 2026-12-17

### Changed

- `references/discovery.md`: documented the "default" fast path hint and behavior — `default` applies the `(Recommended)` option to questions in the current round; `default for the rest` applies it to all remaining rounds; questions with no recommended option are never guessed (asked explicitly or recorded open).
- `references/question-tools.md`: plain-text fallback and recovery rules updated with the per-round/remaining-round default behavior and matching plain-language frontend option example.
- `SKILL.md`: Phase 0 tells the user once about the `default` / `default for the rest` shortcut.
- `tests/smoke.sh`: added checks that the fast-path hint is documented in discovery, question-tools, and SKILL.md.

## [1.4.1] - 2026-12-17

### Changed

- `references/discovery.md`: plain-language rewrites across the question bank — jargon and acronyms now carry a short gloss in the option label (for example `Data privacy (UU PDP / GDPR)`, `Card payments (PCI-DSS)`, `Health data (HIPAA)`, `Virtual server (Hetzner/DigitalOcean)`, `Monorepo (one repo)`, `Contact or inquiry`) and a plain description; uptime options explain monthly downtime; frontend/backend/auth/database/monitoring/backup questions spell out what each term means; Round 6 asks for a "folder name" instead of "folder slug".
- `references/question-tools.md`: authoring contract now requires plain-language option labels with a short gloss for technical terms or acronyms, because some UIs show only the label.
- `tests/check-question-bank.pl`, `tests/smoke.sh`: reject bare-acronym option labels (e.g. `PCI-DSS` or `HIPAA` without a gloss) and cover the rule in the smoke test.

## [1.4.0] - 2026-12-17

### Added

- **Web launch checklist** (`references/checklists/web-launch.md`), scaffolded to `docs/checklists/web-launch.md`: 20 evidence-based items (`WL-01`–`WL-20`) in four sections — appearance/navigation/UX (real-phone check, one goal per page, specific CTA copy, contact placement, working links, helpful 404, text contrast); conversion/forms/trust (real social proof, easy forms, confirmation message, privacy policy page); SEO/branding/sharing (unique titles, meta description, Open Graph image, favicon, alt text); technical/data/testing (`robots.txt` + `noindex`, sitemap + Search Console, analytics from day one, cross-device/cross-browser matrix). Includes an applicability table and `N/A` rules for projects without a web UI.
- **Conditional web gates**: Gate 1 `G1-15` (web launch requirements defined or `N/A — no web UI`), Gate 2 `WR-01` (web launch checklist complete with evidence; failing applicable items block deployment), Gate 3 `PD-09` (live re-check of metadata, robots/sitemap, analytics, and real-device smoke).
- **Discovery Rounds 5C–5D** (`references/discovery.md`): conditional web questions (search visibility, conversion goal, contact channel, analytics), asked only for projects with a web UI and within the portable question-bank limits.
- **Requirements checklist items** `CHK-063`–`CHK-068` and pre-execution item `PRE-015` for web launch requirements.

### Changed

- `references/document-templates/09-uiux-spec.md`: added page inventory/goals/CTAs, navigation and contact channels, trust/social proof table, forms and confirmation copy, helpful 404 state, color contrast pairs, real-device mobile rules, SEO/share metadata table (titles, meta descriptions, Open Graph, favicon), image alt-text rules, measurement/analytics plan (events, traffic sources, exit pages, consent).
- `references/document-templates/02-prd.md`: NFR rows for SEO/sharing and analytics/privacy; §10 web conversion and trust (conversion goal, contact channels, response time, analytics owner, privacy route, social proof inventory).
- `references/document-templates/03-srs.md`: NFR-13–NFR-16 (accessibility, web analytics/form privacy, SEO/sharing, compatibility) and privacy data classification note for form/analytics/newsletter data.
- `references/document-templates/11-test-plan.md`: §9 web quality and compatibility tests — compatibility matrix (real phones, laptop, older device; Chrome, Safari, Firefox, Edge) and test cases `TC-W01`–`TC-W12` mapped to `WL-01`–`WL-20`.
- `references/document-templates/12-deployment-plan.md`: pre-deploy and post-deploy web checks (robots/sitemap/Search Console, analytics, Open Graph/favicon/privacy links, real-device smoke) and §10 web launch record.
- `references/document-templates/00-index.md`: brief fields for web presence, conversion goal, contact channel, analytics; web launch checklist in the document map; gates `WR-01`/`PD-09`.
- `references/security-gates.md`, `references/phase-planning.md`, `references/vibe-coding/00-project-rules.md`, `07-frontend-agent.md`, `08-qa-agent.md`, `15-workflow.md`, `18-testing-standard.md`, `references/scaffold/AGENTS.md`, `references/scaffold/README.md`: web launch rules, Definition of Done, gate evidence, and test standards integrated (with `N/A — no web UI` for non-web projects).
- `scripts/scaffold.sh`, `scripts/validate-docs.sh`, `tests/smoke.sh`: scaffold the web launch checklist, validate required anchors (SRS NFR-16, UI/UX §4/§14/§15, test plan compatibility matrix, deployment web launch record), and smoke-test the new checklist and anchors.
- `README.md`, `README.id.md`, `SKILL.md`: documented the web launch checklist, `G1-15`/`WR-01`/`PD-09`, and the third checklist.

## [1.3.0] - 2026-12-17

### Added

- **Portable interactive question protocol** (`references/question-tools.md`): harness matrix for OpenCode, Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, Antigravity, and Cline/Roo/Kilo; canonical authoring limits derived from the strictest harness; field-by-field mapping per tool; plain-text fallback format; recovery rules for missing, disabled, failed, or auto-skipped tools.
- **Question-bank contract checker** (`tests/check-question-bank.pl`), run by `tests/smoke.sh`: enforces at most 3 questions per round/call, header ≤12 characters, questions ending in `?`, 2–3 options (2–4 for multi-select), 1–5 word labels, a one-line description per option, and no hardcoded `Other` option; also verifies the checker rejects an invalid sample bank.

### Changed

- `references/discovery.md`: rounds split into batches of at most 3 questions (Rounds 1A–5B — 3+2, 3+1, 3, 3+3+2, 2, 3+1); all headers ≤12 characters; options trimmed to 2–3 (2–4 for multi-select); option labels and descriptions separated so descriptions map to tool fields; recommended option first; multi-select fallback to a plain-text checklist for tools without a flag (Codex, Cline/Roo/Kilo); free-text rules per harness.
- `references/clarify.md`: keeps at most 5 questions per run but asks them in batches of at most 3; uses the portable limits and plain-text fallback.
- `references/integrations.md`: Round 4 questions flow through the portable protocol; option labels aligned with `references/discovery.md`; skills directories added for Cursor, Gemini CLI, and Antigravity.
- `SKILL.md`: Phase 0, hard rule 9, Phase 2.5, References, and Portability updated to use the portable question protocol; `references/question-tools.md` listed.
- `README.md`, `README.id.md`: harness support expanded, "Portable interactive questions" section added, install directories for Codex/Cursor/Copilot/Gemini CLI/Antigravity added, repo structure and development commands updated.
- `CONTRIBUTING.md`: question-bank limits recorded as an editing rule.

## [1.2.0] - 2026-12-17

### Added

- **Scope guard** (`references/scope-guard.md`): skill scope, agent-facing scope contract (`docs/00-index.md` §1.1 — in/out scope, non-goals, allowed paths, read-only areas, forbidden actions, approved dependencies, data boundaries), scope-creep signals, and the `CR-xx` change-request protocol.
- **Pre-execution checklist** (`references/checklists/pre-execution.md`): 20 agent-owned, user-confirmed readiness items across scope, documents/gates, phase readiness, environment/secrets, and evidence/stop conditions, scaffolded to `docs/checklists/pre-execution.md`.
- **Execution readiness record** `docs/00-index.md` §2.5 and Gate 1 item **`G1-14`**; Definition of Ready per phase in `references/phase-planning.md` and `references/vibe-coding/04-planner-agent.md`.
- **`scripts/preflight.sh`**: deterministic execution-readiness check (validator clean, scope contract, checklist complete, active phase traceable, memory handoff) before Phase 4.
- **Memory protocol** (`references/memory-protocol.md`): read/write triggers, entry types and IDs, status values, quality bar, session handoff format, compaction/archive rules, review cadence, health check, anti-patterns.
- **Project memory template rewrite** (`references/vibe-coding/14-project-memory.md`): invariants, ADRs with context/options/rationale/consequences/status/evidence, lessons learned with applied-in field, glossary, constraints/assumptions with expiry, open questions/risks, known issues, session handoff log, environment notes, archive, and memory health check.
- **Gate 2 item `VR-12`**: memory audit before deployment.
- Scaffold `AGENTS.md` gains **Scope boundaries** and **Before you write code** sections plus memory read/handoff rules.

### Changed

- `SKILL.md`: new hard rules 12–14 (scope guard, execution readiness, project memory); Phase 2 fills scope boundaries and initial memory; Phase 3 adds execution-readiness steps; Phase 4 reads memory and runs preflight; Phase 5 adds `VR-12`; Phase 6 records deploy results in memory.
- `references/vibe-coding/00-project-rules.md`, `03-orchestrator.md`, `04-planner-agent.md`, `15-workflow.md`, `references/scaffold/AGENTS.md`, `references/scaffold/README.md`, `references/vibe-coding/README.md`: scope contract, preflight/`G1-14`, and memory read/handoff integrated into the workflow, gates, and Definition of Ready/Done.
- `references/phase-planning.md`, `references/converge.md`, `references/security-gates.md`: Definition of Ready, memory handoff in DoD/handoff, `CR-xx` protocol, `G1-14`, `VR-12`.
- `scripts/validate-docs.sh`: requires `docs/checklists/pre-execution.md` and checks the scope contract, execution-readiness record, pre-execution checklist link, and memory handoff log.
- `tests/smoke.sh`: covers the new checklist, validator checks, and preflight pass/fail cases.
- `README.md`, `README.id.md`, `CONTRIBUTING.md`, `.github/PULL_REQUEST_TEMPLATE.md`, CI: document the new artifacts and run `preflight.sh` checks.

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
