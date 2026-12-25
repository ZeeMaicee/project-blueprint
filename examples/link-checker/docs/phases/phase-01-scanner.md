# Phase 01 — CLI foundation and Markdown scanner

| Field | Value |
|---|---|
| Status | Done |
| Depends on | — |
| Goal | A working `linkchecker <dir>` command that scans Markdown files and reports broken relative links, missing files, and missing heading anchors |
| Stories / requirements | US-01 (P1), FR-01, NFR-01, NFR-07 |

## Scope

- In scope: repository setup, Markdown discovery, fenced/inline code skipping, relative link and heading-anchor resolution, path containment, single-pass text output, unit tests and benchmark fixture.
- Out of scope: JSON report and exit-code contract (Phase 02), packaging, release workflow, external URL checks.

## Tasks

### Setup

- [x] T-001 [FR-01] [`tests/test_scanner.py`] Write failing tests for a broken relative link, a missing target file, and a missing heading anchor (TC-01).
- [x] T-002 [FR-01] [`src/linkchecker/scanner.py`] Implement the Markdown walk, code-fence skipping, link extraction, and heading-slug index.

Checkpoint: `python -m unittest tests/test_scanner.py` fails for the right reasons, then passes after T-002.

### Foundational

- [x] T-003 [NFR-07] [`src/linkchecker/scanner.py`] Resolve each link target relative to the linking file and reject paths that escape the scan root (TC-04).
- [x] T-004 [FR-01] [`src/linkchecker/__main__.py`] Wire the directory argument and scanner findings to a file:line text report.
- [x] T-005 [NFR-01] [`src/linkchecker/scanner.py`] Add the 500-file benchmark fixture and confirm the scan stays under 2 seconds (TC-02).

Checkpoint: `python -m unittest discover -s tests` passes; `python -m linkchecker docs` exits 0.

### Polish & security

- [x] T-006 [SC-01] [`src/linkchecker/__main__.py`] Review the runtime for network imports, secret access, and shell execution from link text.

Checkpoint: import review and `python -m compileall src tests` pass.

## Acceptance criteria

- [x] AC-01 A relative link to a missing file is reported with file, line, target, and reason `missing_file` (FR-01).
- [x] AC-02 A link to a missing heading anchor is reported with reason `missing_anchor`; links inside fenced code or inline code are ignored (FR-01).
- [x] AC-03 Scanning 500 generated Markdown files finishes in under 2 seconds (NFR-01).

## Security checks

- [x] SC-01 Runtime code imports no networking module and executes no shell command from link text (NFR-02, NFR-07).

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | Unit test fixture for broken link and missing file, plus `python -m linkchecker docs` | Passed — file and line reported; 8 tests, 0 failures (`docs/evidence/phase-01-tests.txt`) |
| AC-02 | Fenced-code and heading-anchor fixtures in the phase 01 unit tests | Passed — anchor finding emitted, fenced link ignored (`docs/evidence/phase-01-tests.txt`) |
| AC-03 | Timed 500-file benchmark in the phase 01 test suite | Passed — 0.41 s for 500 files (`docs/evidence/phase-01-tests.txt`) |
| SC-01 | `python -m compileall src tests` and runtime import review | Passed — stdlib imports only; no subprocess or socket (`docs/evidence/phase-01-tests.txt`) |
| Converge | Review all open gaps | Converged — no open gaps, no CT tasks |

## Notes

- Setext-style headings remain a known limitation (KI-001 in `docs/agents/14-project-memory.md`).
- No change requests were raised in this phase.

<!-- project-blueprint: v1.14.0 -->
