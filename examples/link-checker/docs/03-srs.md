# 03 — SRS: Software Requirement Specification

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | SRS |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (tech lead) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | PRD, SAD, Test Plan |

> Approved by the tech lead on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## 1. Introduction

### 1.1 Purpose

Specify the functional and non-functional requirements for the Link Checker v1 CLI so that design, tests, and phase tasks can trace back to them.

### 1.2 Scope

Link Checker reads Markdown files below a target directory, extracts relative links and heading anchors, and reports findings. It does not fetch network resources, modify files, or persist a database.

### 1.3 Definitions

| Term | Definition |
|---|---|
| Relative link | Markdown link destination that is not an absolute URL, `mailto:`, or pure anchor |
| Heading anchor | GitHub-style slug generated from a Markdown heading, prefixed with `#` in a link |
| Finding | One broken link or missing anchor, reported with file, line, and reason |
| Scan root | Absolute path of the directory passed on the command line |

## 2. Overall description

A single-process Python 3.11 CLI with no runtime dependencies. It runs on developer laptops and CI runners, reads only files below the scan root, writes a report to stdout, and exits with a documented status code.

## 3. Functional requirements (detailed)

### FR-01 — Scan relative links and heading anchors

| Field | Value |
|---|---|
| Priority | Must |
| Related | BR-01, BR-02, US-01 |
| Preconditions | The scan root exists and is readable |
| Main flow | 1. Walk the scan root for `*.md` files. 2. Skip fenced code blocks and inline code spans. 3. Extract relative link destinations. 4. Resolve file targets relative to the linking file. 5. For targets with a `#fragment`, build the target heading slug index. 6. Emit one finding per broken link or missing file/anchor. |
| Alternative flows | A link with only `#anchor` resolves against the linking file; percent-encoded spaces are decoded before lookup |
| Postconditions | No files are modified; findings are printed to stdout |
| Validation rules | Paths containing `..` that leave the scan root are rejected as findings; links inside code fences or inline code are ignored |
| Error handling | Unreadable file: report an error finding and continue; target directory missing: exit code 2 |

### FR-02 — JSON report and exit codes

| Field | Value |
|---|---|
| Priority | Should |
| Related | BR-03, US-02 |
| Preconditions | FR-01 runs successfully |
| Main flow | 1. Parse `--format text\|json` (default `text`). 2. Emit the report in the chosen format. 3. Exit 0 when there are no findings, 1 when there are findings, 2 on usage errors or a missing directory. |
| Alternative flows | `--quiet` prints only the summary line; `--no-color` disables ANSI color |
| Postconditions | JSON output is a single object with `schema_version`, `root`, `summary`, and `findings` |
| Validation rules | Unknown `--format` value exits 2; every JSON finding has `file`, `line`, `reason`, `target` |
| Error handling | Invalid arguments print usage to stderr and exit 2 |

## 4. Use cases

| ID | Actor | Use case | Related FR |
|---|---|---|---|
| UC-01 | Maintainer | Run a local scan before a pull request | FR-01 |
| UC-02 | CI pipeline | Run a scan in JSON mode and gate the merge | FR-02 |

## 5. Non-functional requirements

| ID | Category | Requirement | Target / measure | Verification |
|---|---|---|---|---|
| NFR-01 | Performance | Scan 500 Markdown files of about 2 MB total | Under 2 s on a 2020 laptop | Timed test TC-02 |
| NFR-02 | Availability | Works fully offline; no network calls at runtime | Zero network imports or requests | Test TC-03 with network disabled |
| NFR-03 | Security | MFA for maintainers on GitHub and PyPI; release publishing uses OIDC trusted publishing | Enforced on both accounts | Audit TC-08 |
| NFR-04 | Security | Secrets never in git; secret scanning in CI | 0 findings | CI log TC-08 |
| NFR-05 | Security | Least privilege: CI workflow permissions read-only except the release job; no long-lived PyPI token | Documented and enforced | Workflow review TC-08 |
| NFR-06 | Security | Backups follow 3-2-1-1-0; restore drill passes with 0 errors | Drill passed every month | DRP evidence TC-08 |
| NFR-07 | Security | Input validation: resolve every path and reject links that escape the scan root; never execute shell commands from link text | No path outside the scan root is read | Test TC-04 |
| NFR-08 | Privacy | No telemetry and no personal data; the report contains only repository-relative paths | Zero network calls, zero analytics | Test TC-09 |
| NFR-09 | Scalability | Scan 5,000 Markdown files | Under 20 s and under 256 MB memory | Benchmark TC-07 |
| NFR-10 | Usability | Every finding states file, line, target, and reason; `--help` lists every flag | 100% of findings and flags covered | Test TC-09 |
| NFR-11 | Maintainability | Standard library only at runtime; unit tests cover at least 80% of statements | 0 runtime dependencies | Packaging and coverage check TC-09 |
| NFR-12 | Compliance | MIT license; no personal or regulated data processed | License file present | Test TC-09 |
| NFR-13 | Accessibility | N/A — no web UI | N/A — no web UI | N/A — no web UI |
| NFR-14 | Privacy (web analytics and forms) | N/A — no web UI | N/A — no web UI | N/A — no web UI |
| NFR-15 | SEO and sharing | N/A — no web UI | N/A — no web UI | N/A — no web UI |
| NFR-16 | Compatibility | N/A — no web UI | N/A — no web UI | N/A — no web UI |

Web quality NFRs (NFR-13–NFR-16) apply to projects with a web UI; they are marked N/A here because Link Checker is a CLI.

## 6. External interfaces

| Interface | Type | Description | Owner |
|---|---|---|---|
| CLI arguments | local process | `linkchecker <dir> [--format text\|json] [--quiet]` | Dewi Lestari |
| Filesystem | local storage | Read-only access to Markdown files below the scan root | Dewi Lestari |
| stdout / stderr | local process | Report output and usage errors | Dewi Lestari |

## 7. Data requirements

| Data entity | Classification | Source | Retention | Notes |
|---|---|---|---|---|
| Markdown file | Internal | Scan root | Not stored | Read and discarded after the scan |
| Finding | Internal | Scanner | Report only | Contains repository-relative paths only |
| JSON report | Internal | `--format json` | Caller-controlled stdout | No PII, no absolute home paths in `file` |

## 8. Constraints and assumptions

- Python 3.11 or newer; runtime standard library only.
- No database, no network, no file writes during a scan.
- CLI is distributed as a Python package on PyPI.

## 9. Acceptance criteria

- A broken relative link, a missing target file, and a missing heading anchor each produce a finding with file, line, target, and reason.
- `--format json` emits schema version 1 with the documented keys; exit codes are 0 (clean), 1 (findings), and 2 (usage error).
- No path outside the scan root is read, and the runtime imports no networking module.

## 10. Traceability matrix

| BR | FR | NFR | Test case |
|---|---|---|---|
| BR-01 | FR-01 | NFR-01, NFR-02, NFR-07 | TC-01, TC-02, TC-03, TC-04 |
| BR-02 | FR-01 | NFR-03, NFR-04, NFR-05, NFR-06, NFR-08 | TC-03, TC-08, TC-09 |
| BR-03 | FR-02 | NFR-09, NFR-10, NFR-11, NFR-12 | TC-05, TC-06, TC-07, TC-09 |

## 11. Approval

Reviewer role: Tech lead. Approved by Dewi Lestari on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] All template placeholders replaced
- [x] Every FR has a detailed block with flows and errors
- [x] Security and privacy NFRs are explicit and measurable
- [x] Web quality NFRs (accessibility, privacy/analytics, SEO/sharing, compatibility) are filled or marked N/A
- [x] Traceability matrix complete
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
