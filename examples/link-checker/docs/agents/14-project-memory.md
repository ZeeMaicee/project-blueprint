# 14 — Project Memory

| Field | Value |
|---|---|
| Project | Link Checker |
| Pack | Vibe Coding |
| Version | 1.0 |
| Status | Approved |
| Created | 2026-12-10 |
| Used by | All agents |
| Owner | Orchestrator |

## 1. How to use

Project memory keeps decisions, lessons, constraints, open questions, and session handoffs across sessions and agents. It is not a chat transcript and not a second copy of the specification.

- **Start of every session/phase:** read the last session handoff (§9), open questions/risks (§7), due constraints/assumptions (§6), and the ADRs relevant to the active phase.
- **Before ending a session or phase:** append a session handoff (§9) and update any decisions, lessons, issues, or questions you created.
- **Append-only:** never delete or rewrite accepted decisions and lessons. Mark them `Superseded` or move them to Archive (§11) with a date and reason.
- **Evidence first:** every ADR, lesson, and issue links to a document section, phase, test, incident, or user instruction.
- **Never store secrets, tokens, credentials, PII, or customer data here.** Reference the secret manager location instead.
- **Source of truth:** requirements live in `docs/01-brd.md` → `docs/14-drp.md`; status lives in `docs/00-index.md`; if memory conflicts with them, stop and ask which is correct.

## 2. Project invariants and hard rules

| ID | Invariant / hard rule | Source |
|---|---|---|
| INV-01 | No runtime network access, no telemetry, no shell execution from link text | `docs/03-srs.md` NFR-02, NFR-07, NFR-08 |
| INV-02 | Standard library only at runtime; no database; no stored user data | `docs/03-srs.md` NFR-11, `docs/04-sad.md` ADR-01/02 |
| INV-03 | Backup 3-2-1-1-0; MFA on GitHub and PyPI; OIDC trusted publishing only | `docs/04-sad.md` §6–§7 |
| INV-04 | Path resolution stays inside the scan root | `docs/03-srs.md` NFR-07 |

## 3. Decision log (ADR)

| ID | Date | Status | Decision | Context | Alternatives considered | Rationale | Consequences | Owner | Evidence | Supersedes |
|---|---|---|---|---|---|---|---|---|---|---|
| ADR-001 | 2026-12-12 | Accepted | Python 3.11 standard-library-only CLI, no database | Offline link checking for Markdown docs | Node.js; Go; SQLite cache | Zero runtime dependencies; audience has Python; stateless scans | Small codebase; all features limited to stdlib capabilities | Dewi Lestari | `docs/04-sad.md` §4 | — |
| ADR-002 | 2026-12-12 | Accepted | JSON report schema v1 with `--format json` and exit codes 0/1/2 | CI needs a stable contract | SARIF; JUnit XML | Minimal shape covers findings and counts without extra dependencies | Schema changes require `schema_version` bump | Dewi Lestari | `docs/03-srs.md` FR-02, `docs/07-ddd.md` §1 | — |

Status values: `Proposed`, `Accepted`, `Superseded`, `Rejected`. Keep a summary in `docs/00-index.md` §6 and the full record here.

## 4. Lessons learned

| ID | Date | Status | Trigger | Lesson | Action taken | Applied in | Evidence |
|---|---|---|---|---|---|---|---|
| LL-001 | 2026-12-16 | Applied | Anchor false negative on percent-encoded spaces | Decode percent-encoding before heading-slug lookup | Added fixture and decode step in scanner | `phase-01-scanner.md` T-003, TC-01 | `docs/evidence/phase-01-tests.txt` |
| LL-002 | 2026-12-18 | Applied | JSON report needed stable ordering for CI diffs | Sort findings by file then line before rendering | Added sort in report renderer and test assertion | `phase-02-report-release.md` T-006, TC-05 | `docs/evidence/phase-02-tests.txt` |

Status values: `New`, `Applied`, `Retired`.

## 5. Glossary

| Term | Canonical meaning | Avoid / synonyms |
|---|---|---|
| Relative link | Markdown link whose destination is not an absolute URL, `mailto:`, or pure anchor | internal link, local URL |
| Heading anchor | GitHub-style slug for a Markdown heading, used with `#` in a link | fragment, hash |
| Finding | One reported broken link or missing anchor with file, line, target, reason | error, warning, defect |
| Scan root | Absolute directory passed to the CLI; no read outside it | workspace, target dir |

## 6. Constraints and assumptions

| ID | Type | Statement | Source / owner | Expires / review date | Status |
|---|---|---|---|---|---|
| C-001 | Constraint | Runtime is Python 3.11+ with standard library only | `docs/03-srs.md` NFR-11 | Review at v1.1 | Active |
| A-001 | Assumption | Target users have Python 3.11+ locally and in CI | `docs/01-brd.md` §7 | 2027-06-01 | Active |
| A-002 | Assumption | External URL checking stays out of scope for v1 | `docs/02-prd.md` §12 Q-01 | Review at v1.1 | Active |

Status values: `Active`, `Expired`, `Invalidated`. Review expired assumptions at every phase end and before Gate 2.

## 7. Open questions and risks

| ID | Type | Question / risk | Impact | Owner | Due | Status | Resolution |
|---|---|---|---|---|---|---|---|
| Q-001 | Question | Should v1 check external URLs? | Scope | Rina Pratama | 2026-12-11 | Resolved | Out of scope; offline only |
| Q-002 | Question | Should the JSON report include suggested fixes? | Scope | Rina Pratama | 2026-12-11 | Resolved | No — report only |
| R-001 | Risk | Heading slug algorithm drifts from GitHub rendering | False positives | Dewi Lestari | 2027-01-08 | Open | Fixture coverage; monitor issues |
| R-002 | Risk | Single-maintainer bus factor | Response time | Rina Pratama | 2027-01-08 | Open | Runbook and restore drill evidence |

Status values: `Open`, `Resolved`, `Accepted`, `Expired`.

## 8. Known issues

| ID | Issue | Impact | Workaround | Status | Owner | Evidence |
|---|---|---|---|---|---|---|
| KI-001 | Setext-style headings are not indexed as anchors | Minor false positive | Use ATX headings (`#`) | Open | Dewi Lestari | `docs/13-operations-runbook.md` §9 |
| KI-002 | External HTTP(S) links are not checked | Out-of-scope links unchecked | Use a separate online checker | Closed | Rina Pratama | `docs/02-prd.md` §2 |

Status values: `Open`, `Mitigated`, `Closed`.

## 9. Session handoff log

| ID | Date | Phase | Summary | Files / areas | Tests / evidence | Next step | Blockers |
|---|---|---|---|---|---|---|---|
| SH-001 | 2026-12-10 | — | Initial memory created; documents scaffolded | `docs/` | — | Fill Stage 1 documents and get Stage 1 sign-off | — |
| SH-002 | 2026-12-15 | Phase 01 | Stages 1–4 approved, G1-14 confirmed; scanner and CLI implemented | `src/linkchecker/`, `tests/` | 8 tests passed; `docs/evidence/phase-01-tests.txt` | Plan Phase 02 JSON report and packaging | — |
| SH-003 | 2026-12-20 | Phase 02 | JSON report, packaging, security and backup checks complete; closeout ready | `src/linkchecker/report.py`, `pyproject.toml`, `docs/evidence/` | 14 tests passed; self-scan 0 findings; `docs/evidence/phase-02-tests.txt` | Gate 2 release review; keep monthly restore drill | — |

## 10. Environment and access notes

| Item | Value (no secret values) |
|---|---|
| Staging URL | Not applicable — no hosted environment |
| Production URL | `https://pypi.org/project/linkchecker/` (release only) |
| Secret manager | GitHub Actions secrets for CI settings; release uses OIDC trusted publishing with no stored token |
| Backup location | Offsite object bucket bare mirror + offline encrypted archive (see `docs/14-drp.md` §4) |
| On-call contact | Maintainer rotation: Rina Pratama (L1), Dewi Lestari (L2) |

## 11. Archive

| ID | Type | Archived on | Reason | Pointer / replacement |
|---|---|---|---|---|
| — | — | — | — | — |

## 12. Memory health check

- [x] Last session handoff is current (date, phase, next step, blockers).
- [x] Every accepted ADR has context, options, rationale, consequences, status, and evidence.
- [x] Every lesson says what changed and where it was applied.
- [x] Open questions and risks have owners and due dates.
- [x] Constraints and assumptions are current; expired ones are marked.
- [x] Glossary matches the canonical documents; no conflicting terms.
- [x] Closed/superseded entries are archived, not deleted.
- [x] No secrets, tokens, PII, or customer data.
- [x] Memory agrees with `docs/00-index.md` §6 and the phase tracker.
- [x] A new agent can resume from this file plus the active phase file.

## 13. Rules

- Append, do not rewrite history.
- Link evidence for every decision, lesson, and issue.
- Never store secrets, tokens, credentials, or personal data.
- Update after every phase, incident, user correction, scope change, and before ending a session.
- Review and archive during the converge check and before Gate 2.

<!-- project-blueprint: v1.14.0 -->
