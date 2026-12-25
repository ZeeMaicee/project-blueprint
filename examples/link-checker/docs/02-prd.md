# 02 — PRD: Product Requirement Document

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | PRD |
| Version | 1.0 |
| Status | Approved |
| Owner | Rina Pratama (product owner) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | BRD, SRS, UI/UX Spec |

> Approved by the product owner on 2026-12-11; recorded in `docs/00-index.md` §2.3.

## 1. Product vision

Link Checker is a small offline command-line tool for maintainers and contributors who publish Markdown documentation. It walks a folder, verifies every relative link and heading anchor, and fails fast with precise file-and-line findings so broken documentation never reaches readers.

## 2. Goals and non-goals

### Goals

- Find broken relative links and missing heading anchors in one command.
- Run offline with no configuration and no third-party runtime dependencies.
- Give CI a stable JSON report and exit codes.

### Non-goals (v1)

- Checking external HTTP(S) URLs.
- A graphical interface, browser extension, or hosted dashboard.
- Automatic link rewriting.

## 3. Target users and personas

| Persona | Role | Key need | Pain today |
|---|---|---|---|
| P-01 | Docs maintainer | Gate links before publishing | Broken links found by readers after release |
| P-02 | Contributor | Run the same check locally | Inconsistent or missing local validation |

## 4. User journeys

1. Maintainer runs `linkchecker docs` before opening a pull request and fixes reported findings.
2. CI runs `linkchecker docs --format json` and fails the build when the exit code is 1.
3. Contributor installs the package, runs it on a single folder, and reads file:line findings.

## 5. User stories

| ID | As a | I want | So that | Priority | Acceptance criteria |
|---|---|---|---|---|---|
| US-01 | docs maintainer | scan a folder and see each broken relative link with its file and line | I can fix links before publishing | Must | Exit code 1 and one finding per broken link with `file:line` |
| US-02 | CI maintainer | receive a JSON report and distinct exit codes | pipeline rules can gate merges reliably | Must | `--format json` emits schema v1; exit 0 clean, 1 findings, 2 usage error |

## 6. Functional requirements

| ID | Requirement | Related BR | Related story | Priority |
|---|---|---|---|---|
| FR-01 | Scan a directory tree for `*.md` files and report broken relative links, missing target files, and missing heading anchors with file and line | BR-01 | US-01 | Must |
| FR-02 | Support a JSON report with `--format json` and exit codes 0 (clean), 1 (findings), 2 (usage error) | BR-03 | US-02 | Should |

## 7. Non-functional summary

Full details live in SRS §5.

| Area | Target |
|---|---|
| Performance | 500 Markdown files scanned in under 2 seconds |
| Availability | Fully offline; no network calls |
| Security | No secrets, no shell execution, path resolution confined to the target root; MFA on publishing accounts |
| Scalability | 5,000 files in under 20 seconds, under 256 MB memory |
| Compliance | MIT license; no personal data processed; no web quality NFRs apply |
| Accessibility | CLI text output readable in a terminal; no web UI |
| SEO and sharing | N/A — no web UI |
| Analytics and privacy | No telemetry, no analytics, no data collection |

## 8. Release scope

| Release | Included features | Target date |
|---|---|---|
| MVP (v0.1) | FR-01 scanner and plain-text report | 2026-12-16 |
| v1.0 | FR-02 JSON report, packaging, self-scan in CI | 2026-12-20 |

## 9. Success metrics

| Metric | Baseline | Target | Measured by |
|---|---|---|---|
| Broken internal links released | Unknown (manual checks) | 0 | CI self-scan |
| Scan runtime on 500 files | Not measured | < 2 s | Timed unit test |
| Exit-code contract regressions | Not measured | 0 | TC-05, TC-06 |

## 10. Web conversion and trust (only if the project has a web UI)

N/A — no web UI. The project ships a command-line interface only; no pages, forms, analytics, or web launch checks apply.

## 11. Dependencies and assumptions

- Runtime: Python 3.11 or newer, standard library only.
- CI: GitHub Actions with secret scanning enabled.
- Distribution: PyPI trusted publishing from GitHub Actions.

## 12. Open questions

| ID | Question | Owner | Due | Status |
|---|---|---|---|---|
| Q-01 | Should v1 check external URLs? | Rina Pratama | 2026-12-11 | Answered — out of scope; offline only |
| Q-02 | Should the report include suggested fixes? | Rina Pratama | 2026-12-11 | Answered — no; report only |

## 13. Approval

Reviewer role: Product owner. Approved by Rina Pratama on 2026-12-11; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] All template placeholders replaced
- [x] Every user story has acceptance criteria
- [x] Functional requirements map to BRD IDs
- [x] Web conversion, trust proof, contact channels, analytics, and privacy policy defined (or N/A)
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
