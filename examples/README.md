# Examples

This directory contains complete, validated Project Blueprint projects you can read as references.

## `link-checker`

A finished **Lean mode** example for a Python 3.11 standard-library CLI that checks Markdown files for broken relative links, missing target files, and missing heading anchors. It was generated with:

```sh
bash scripts/scaffold.sh examples/link-checker "Link Checker" --mode lean
```

and then filled in like a real project, through every stage and both implementation phases.

### What it demonstrates

- **Staged sign-off** — all four stages `Approved` in `docs/00-index.md` §2.3, every document row signed, every decision in §2.4 initialed.
- **Lean omissions and `N/A` documents** — `05-hld.md`, `06-lld.md`, and `10-tdd.md` are skipped by Lean mode; `08-api-spec.md` is `N/A — no API` and `09-uiux-spec.md` is `N/A — no UI`; `docs/checklists/web-launch.md` is `N/A — no web UI`; web quality NFRs (`NFR-13`–`NFR-16`) are `N/A — no web UI`.
- **Traceable phases** — `docs/phases/phase-01-scanner.md` and `docs/phases/phase-02-report-release.md` are `Done`, with `T-001`–`T-013` tagged to requirements, `[x]` acceptance criteria and security checks, and completed verification evidence that cites real files under `docs/evidence/`.
- **Closeout, not deploy** — `docs/00-index.md` §5 shows Gate 1 `Passed` and Gate 2/Gate 3 still `Not started`; `docs/12-deployment-plan.md` is written but the release itself is a separate gate.
- **Project memory** — `docs/agents/14-project-memory.md` records invariants, ADRs, lessons, constraints, open risks, handoffs (`SH-001`–`SH-003`), and a current health check.
- **Scaffold metadata** — `.project-blueprint.json` and the `<!-- project-blueprint: v1.14.0 -->` marker at the end of every generated Markdown file.

### Verify it

Run these from the skill root:

```sh
# Document validation and closeout preflight
bash scripts/validate-docs.sh examples/link-checker
bash scripts/preflight.sh examples/link-checker --closeout

# Requirement → task → test → evidence traceability
bash scripts/trace-report.sh examples/link-checker --strict

# Upgrade check: filled documents are customized, so nothing is overwritten
bash scripts/upgrade.sh examples/link-checker --dry-run
```

Expected results: `Result: PASS`, `Result: CLOSEOUT READY`, `Result: PASS`, and `Result: DRY RUN (no files changed)`. Because every document was filled by hand after scaffolding, `upgrade.sh` lists them as `manual merge (customized)` and would write `*.blueprint-new` beside them rather than touching the originals.

### Read it in this order

1. `docs/00-index.md` — brief, scope contract, sign-off, trackers, gates.
2. `docs/01-brd.md`, `docs/02-prd.md`, `docs/03-srs.md` — why, what, and measurable requirements (including the `N/A` web NFRs).
3. `docs/04-sad.md`, `docs/07-ddd.md` — architecture, threat model, backup design, and logical report model.
4. `docs/11-test-plan.md`, `docs/12-deployment-plan.md`, `docs/13-operations-runbook.md`, `docs/14-drp.md` — tests, release, operations, and recovery.
5. `docs/phases/phase-01-scanner.md` and `docs/phases/phase-02-report-release.md` — execution evidence.
6. `docs/agents/14-project-memory.md` — decisions and handoffs.
