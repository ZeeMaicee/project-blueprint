# 01 — BRD: Business Requirement Document

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | BRD |
| Version | 1.0 |
| Status | Approved |
| Owner | Rina Pratama (docs maintainer) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | PRD, SRS |

> Approved by the sponsor on 2026-12-11; recorded in `docs/00-index.md` §2.3.

## 1. Purpose

Define why the Link Checker CLI exists, what success looks like, and what is explicitly out of scope for v1.

## 2. Business context

Maintainers publish Markdown documentation across dozens of repositories. Relative links between files break silently after a rename or a moved heading, and readers find dead links before the team does. Existing link checkers either require network access, pull in large dependency trees, or only validate absolute URLs. A small offline checker that catches relative links and heading anchors before publishing closes that gap.

## 3. Business objectives

| ID | Objective | Success metric (KPI) | Target | Measurement |
|---|---|---|---|---|
| BO-01 | Ship documentation without broken internal links | Broken internal links per release | 0 | `linkchecker docs` run in CI |
| BO-02 | Keep the check fast enough to run on every commit | Runtime on 500 Markdown files | < 2 s | Timed test in CI |
| BO-03 | Keep adoption friction near zero | Setup steps after Python 3.11 | 0 | Install and run on a clean machine |

## 4. Scope

### In scope

- Scan a local directory tree for Markdown files.
- Report broken relative links, missing target files, and missing heading anchors with file and line.
- Print a human-readable report by default and a JSON report with `--format json`.
- Exit with a documented exit code for CI.

### Out of scope

- Checking external `http://` or `https://` URLs.
- Rewriting or fixing links automatically.
- A hosted service, dashboard, or editor plugin.
- Scanning formats other than Markdown.

## 5. Stakeholders

| Role | Name | Responsibility | Decision authority |
|---|---|---|---|
| Sponsor | Rina Pratama | Budget, priority, final acceptance | Final sign-off |
| Product owner | Rina Pratama | Requirements, release scope | Scope decisions |
| Tech lead | Dewi Lestari | Architecture, code quality | Technical decisions |
| End user rep | Bima Saputra | Contributor experience | Usability feedback |

## 6. Business requirements

| ID | Requirement | Priority | Rationale | Acceptance |
|---|---|---|---|---|
| BR-01 | Catch broken relative links, missing files, and missing heading anchors before publishing | Must | Dead links erode reader trust and support load | A scan reports each broken link with file and line |
| BR-02 | Run offline on a developer laptop with only Python 3.11+ installed | Must | Air-gapped and low-friction adoption | A scan succeeds with network access disabled |
| BR-03 | Emit a machine-readable report for CI and editor tooling | Should | CI needs a stable machine contract | `--format json` emits the documented JSON shape |

Priority values: `Must`, `Should`, `Could`, `Won't` (MoSCoW).

## 7. Assumptions

- Maintainers have Python 3.11 or newer on their machines and in CI.
- Documentation lives in Git repositories with relative Markdown links.
- Absolute URLs change too often for an offline tool to be the right place to check them.

## 8. Constraints

| Type | Constraint | Impact |
|---|---|---|
| Budget | Volunteer maintainer time, no paid infrastructure | Standard library only; GitHub-hosted CI |
| Timeline | v1 within six weeks of approval | Two implementation phases |
| Regulatory | None — tool processes no personal data | MIT license, no data collection |
| Technical | Python 3.11+ only, no third-party runtime dependencies | Simpler install, smaller attack surface |

## 9. Risks

| ID | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R-01 | Markdown link syntax edge cases are parsed incorrectly | Medium | Medium | Fixture-based test suite and fenced-code exclusion |
| R-02 | A directory walk follows a symlink outside the target | Low | High | Resolve and reject paths outside the scan root (NFR-07) |
| R-03 | Single maintainer bus factor | Medium | Medium | Small stdlib codebase, ADRs, restore drill evidence |

## 10. Cost-benefit summary

Estimated effort is one maintainer for about two weeks. The benefit is zero broken internal links at publish time and a reusable check that runs in under two seconds per commit; no hosting cost is incurred.

## 11. High-level timeline

| Milestone | Target date | Owner |
|---|---|---|
| M1 — Scanner and CLI | 2026-12-16 | Dewi Lestari |
| M2 — JSON report, packaging, release checks | 2026-12-20 | Dewi Lestari |
| M3 — Launch readiness review | 2027-01-08 | Rina Pratama |

## 12. Approval

Reviewer role: Sponsor. Approved by Rina Pratama on 2026-12-11; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] All template placeholders replaced
- [x] Every business requirement has an ID and priority
- [x] IDs referenced by PRD remain consistent
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
