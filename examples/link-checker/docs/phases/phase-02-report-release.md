# Phase 02 — JSON report, packaging, and release checks

| Field | Value |
|---|---|
| Status | Done |
| Depends on | Phase 01 |
| Goal | A packaged CLI with the schema-v1 JSON report, documented exit codes, performance benchmark, and recorded security and backup evidence |
| Stories / requirements | US-02 (P1), FR-02, NFR-03, NFR-04, NFR-05, NFR-06, NFR-08, NFR-09, NFR-10, NFR-11, NFR-12 |

## Scope

- In scope: `--format json` renderer, exit-code mapping, 5,000-file benchmark, `pyproject.toml` packaging with zero runtime dependencies, contract checks, and Phase 02 security and restore-drill evidence.
- Out of scope: publishing the release to PyPI (Gate 2), hosted service, external URL checking.

## Tasks

### Setup

- [x] T-007 [FR-02] [`tests/test_report.py`] Write failing tests for the schema-v1 JSON report and exit codes 0, 1, and 2 (TC-05, TC-06).
- [x] T-008 [FR-02] [`src/linkchecker/report.py`] Implement the JSON renderer with sorted findings and summary counts.

Checkpoint: `python -m unittest tests/test_report.py` fails first, then passes after T-008.

### Foundational

- [x] T-009 [FR-02] [`src/linkchecker/__main__.py`] Map clean scans, findings, and usage errors to exit codes 0, 1, and 2.
- [x] T-010 [NFR-09] [`tests/test_performance.py`] Add the 5,000-file benchmark with time and memory assertions (TC-07).
- [x] T-011 [NFR-11] [`pyproject.toml`] Package the CLI with the `linkchecker` console script and zero runtime dependencies (TC-09).
- [x] T-012 [NFR-03] [NFR-04] [NFR-05] [NFR-06] [NFR-12] [`docs/evidence/phase-02-security.txt`, `docs/evidence/phase-02-backup.txt`] Record MFA, secret scan, workflow permissions, OIDC publishing, license, and backup restore-drill evidence (TC-08).

Checkpoint: `python -m unittest discover -s tests` passes; benchmark within budget.

### Polish & security

- [x] T-013 [NFR-08] [NFR-10] [`tests/test_contract.py`] Add contract checks for `--help` flags, no telemetry or network imports, MIT license, and zero runtime dependencies (TC-09).

Checkpoint: contract tests pass and self-scan reports 0 findings.

## Acceptance criteria

- [x] AC-01 `--format json` emits a schema-v1 object with `summary` and `findings` and exits 1 when findings exist (FR-02).
- [x] AC-02 A clean scan exits 0; an unknown flag or missing directory exits 2 with usage on stderr (FR-02).
- [x] AC-03 Scanning 5,000 generated files stays under 20 seconds and under 256 MB (NFR-09).

## Security checks

- [x] SC-01 Release workflow keeps the default token read-only, requests `id-token: write` only in the protected `release` job, and stores no PyPI token (NFR-03, NFR-05).
- [x] SC-02 Secret scanning passes with 0 findings and `.env` stays ignored (NFR-04).

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | `python -m linkchecker examples/broken --format json` | Passed — schema_version 1, 2 findings, exit 1 (`docs/evidence/phase-02-tests.txt`) |
| AC-02 | `python -m linkchecker docs` plus invalid-flag and missing-directory fixtures | Passed — exit 0 clean, exit 2 usage (`docs/evidence/phase-02-tests.txt`) |
| AC-03 | 5,000-file benchmark in the phase 02 performance test | Passed — 5.8 s and 91 MB (`docs/evidence/phase-02-tests.txt`) |
| SC-01 | Workflow permission and secret audit | Passed — read-only default, OIDC only in release job, no stored token (`docs/evidence/phase-02-security.txt`) |
| SC-02 | `gitleaks detect` in CI | Passed — 0 findings (`docs/evidence/phase-02-security.txt`) |
| NFR-06 | Backup configuration review and restore drill | Passed — mirror clone, `git fsck` 0 errors, tag matches, 2 minutes (`docs/evidence/phase-02-backup.txt`) |
| Converge | Review all open gaps | Converged — no open gaps, no CT tasks |

## Notes

- Gate 2 (release to PyPI) and Gate 3 (post-release verification) remain `Not started` in `docs/00-index.md` §5 and are handled separately from closeout.
- Backup restore drill passed on 2026-12-20; monthly cadence continues per DRP.

<!-- project-blueprint: v1.14.0 -->
