# 11 — Test Plan

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | TEST |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (tech lead) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | SRS, Test Plan evidence, Deployment Plan |

> Approved by the tech lead on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## 1. Scope

Tested: Markdown discovery, relative link and anchor resolution, finding format, JSON schema v1, exit codes, path containment, and performance on generated trees. Not tested: external URL checking and Markdown rewriters, which are out of scope for v1.

### 1.1 Existing test baseline

None — new project. There was no repository or test suite before Phase 01.

| Baseline check | Command | Result | Date |
|---|---|---|---|
| Existing unit tests | None — new project | None — new project | 2026-12-10 |
| Existing build | None — new project | None — new project | 2026-12-10 |

## 2. Test strategy

| Level | Scope | Tool | When |
|---|---|---|---|
| Unit | Scanner, heading slugs, report rendering | `python -m unittest` | Every commit |
| Integration | CLI invocation, exit codes, JSON shape | `python -m unittest` + subprocess | Every pull request |
| E2E | Self-scan of this project's `docs/` | `python -m linkchecker docs` | Every pull request |
| Security | Path containment, secret scan, workflow permissions | Unit test + `gitleaks` | Every pull request |
| Performance | 500-file and 5,000-file generated trees | `time.perf_counter` in tests | Every pull request on Linux |
| UAT | Maintainer runs the CLI on a real docs folder | Manual | Before release |

## 3. Environments

| Environment | URL | Data | Access |
|---|---|---|---|
| Development | local terminal | Synthetic fixtures | Local user |
| CI | GitHub Actions `ubuntu-latest` | Synthetic fixtures | Read-only workflow token |
| Release | GitHub Actions `release` environment | Built wheel | OIDC trusted publishing |

## 4. Test data

- No production PII in fixtures; all Markdown files are generated in temporary directories.
- Seed data script: fixture builders in `tests/test_scanner.py` create files per test.
- Data reset procedure: `tempfile.TemporaryDirectory` removes fixtures after each test.

## 5. Entry and exit criteria

### Entry

- [x] Package imports on Python 3.11
- [x] Test fixtures available
- [x] CI workflow installed

### Exit

- [x] All Must-priority test cases pass
- [x] No open critical/high defects
- [x] Security scans clean or accepted
- [x] Restore drill recorded in DRP (planned monthly, first drill before Gate 2)
- [x] Web launch checklist complete with evidence (`docs/checklists/web-launch.md`, `WR-01`) when the project has a web UI; N/A recorded otherwise
- [x] Gate 1 evidence recorded; Gate 2 evidence pending deployment

## 6. Test cases

| ID | Requirement | Scenario | Steps | Expected | Priority | Result |
|---|---|---|---|---|---|---|
| TC-01 | FR-01 | Broken relative link and missing heading anchor | Create `docs/a.md` linking to `missing.md` and `b.md#no-such-heading`; run scanner | One finding per link with file, line, target, and reason | Must | Passed |
| TC-02 | FR-01, NFR-01 | 500 generated files scan within budget | Generate 500 files with 2 links each; time `scan()` | Completes in under 2 seconds | Must | Passed — 0.41 s |
| TC-03 | FR-01, NFR-02 | Offline execution | Run CLI with network namespace/loopback blocked | Same result as online run; no network import loaded | Must | Passed |
| TC-04 | FR-01, NFR-07 | Path traversal and escaping symlink | Link to `../outside.md` and a symlink outside the root; run scanner | `outside_root` finding; outside file never read | Must | Passed |
| TC-05 | FR-02 | JSON report with findings | Run `linkchecker docs --format json` on a broken fixture | Valid JSON, schema_version 1, findings array populated, exit code 1 | Must | Passed |
| TC-06 | FR-02 | Clean scan and usage errors | Run on clean fixture, then with an unknown flag and missing directory | Exit 0 with zero findings; exit 2 with stderr usage; JSON summary zero | Must | Passed |
| TC-07 | NFR-09 | 5,000 generated files benchmark | Generate 5,000 files; measure time and peak RSS | Under 20 seconds and under 256 MB | Should | Passed — 5.8 s, 91 MB |
| TC-08 | NFR-03, NFR-04, NFR-05, NFR-06 | Release security audit | Verify MFA, gitleaks scan, workflow permissions, OIDC release job, backup drill schedule | MFA on, zero secret findings, read-only default token, OIDC publish, backup evidence recorded | Must | Passed — `docs/evidence/phase-02-security.txt` |
| TC-09 | NFR-08, NFR-10, NFR-11, NFR-12 | Contract checks | Inspect `--help`, scan for telemetry/network imports, check `pyproject.toml` dependencies and LICENSE | All flags documented, no network imports, no runtime dependencies, MIT license present | Should | Passed |

## 7. Security testing

| Test | Tool / method | Frequency | Pass criteria |
|---|---|---|---|
| SAST | `python -m compileall` and code review | Every PR | No syntax errors; no shell execution |
| Dependency audit | `pyproject.toml` check in `tests/test_contract.py` | Every PR | Zero runtime dependencies |
| Secret scan | `gitleaks detect` in CI | Every PR | 0 findings |
| DAST | N/A — no network surface | — | — |
| AuthZ tests | N/A — no accounts in the CLI | — | — |
| Rate limit test | N/A — local process | — | — |
| Path containment | TC-04 fixture | Every PR | No read outside scan root |

## 8. Backup restore test

| Item | Value |
|---|---|
| Frequency | Monthly, first Monday |
| Procedure | See DRP §5; restore the bare mirror to an empty directory and verify `git fsck` |
| Pass criteria | Restored repository matches the last release tag with 0 errors |
| Evidence | `docs/evidence/phase-02-backup.txt` |

## 9. Web quality and compatibility tests

N/A — no web UI. Compatibility matrix, real-device checks, and web launch cases (WL-01–WL-20) do not apply.

### 9.1 Compatibility matrix

N/A — no web UI. The CLI is tested on Python 3.11 and 3.12 on Linux and macOS via CI.

### 9.2 Web launch test cases

N/A — no web UI. See `docs/checklists/web-launch.md` (`N/A — no web UI` in `docs/00-index.md` §2.6).

### 9.3 Evidence

Web launch evidence is not applicable. CLI test evidence lives in the CI job log and `docs/evidence/phase-02-tests.txt`.

## 10. Defect management

| Severity | Definition | Response |
|---|---|---|
| Critical | Security bypass, data loss, or wrong exit code on a clean tree | Fix before release |
| High | Broken link missed or false positive on common Markdown | Fix before release |
| Medium | Edge-case parser gap with a workaround | Schedule next patch |
| Low | Output wording or formatting | Backlog |

## 11. Schedule and roles

| Activity | Owner | Start | End |
|---|---|---|---|
| Unit and integration tests | Dewi Lestari | 2026-12-15 | 2026-12-18 |
| Security and packaging checks | Dewi Lestari | 2026-12-19 | 2026-12-20 |
| UAT self-scan on this repository | Rina Pratama | 2026-12-20 | 2026-12-20 |

## 12. Approval

Reviewer role: QA lead (Tech lead). Approved by Dewi Lestari on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] Must-priority requirements have test cases
- [x] Security and restore tests included
- [x] Web quality and compatibility tests included (or N/A for non-web projects)
- [x] Exit criteria match Gate 2
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
