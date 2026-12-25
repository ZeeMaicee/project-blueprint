# 04 — SAD: Software Architecture Document

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | SAD |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (tech lead) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | SRS, DDD, DRP |

> Approved by the tech lead on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## 1. Architecture drivers

| Driver | Source | Impact |
|---|---|---|
| Offline, zero runtime dependencies | BR-02, NFR-02, NFR-11 | Single Python package using only the standard library |
| Correct path resolution | NFR-07 | Scanner resolves every target and refuses paths outside the scan root |
| Fast enough for every commit | BO-02, NFR-01 | Single pass, in-memory heading index, no external process |
| No web UI, no server, no database | PRD §2 non-goals | CLI process only; no hosting, no auth service |
| Supply-chain hygiene | NFR-03–NFR-06 | MFA on maintainer accounts, OIDC trusted publishing, secret scanning, 3-2-1-1-0 backups |

### 1.1 Current state (as-is baseline)

None — new project. There is no existing repository, architecture, or code to preserve.

| Source (doc / repo / path) | What exists today | Gaps or risks | Action (keep / extend / replace) |
|---|---|---|---|
| None — new project | No code, no architecture, no ERD | Everything is to-be | Build from scratch |

## 2. System context

```mermaid
flowchart LR
    DEV[Maintainer laptop] --> CLI[linkchecker CLI]
    CI[CI runner] --> CLI
    CLI --> FS[(Local Markdown files)]
    CLI --> OUT[stdout report]
    REPO[(Git repository mirror)] -.-> DEV
    DF[Release tag workflow] --> PYPI[(PyPI package)]
    PYPI -.-> DEV
    PYPI -.-> CI
```

Actors are maintainers and CI runners. The CLI reads local Markdown files only; the Git repository mirrors and PyPI are release-time concerns, not runtime dependencies.

## 3. Container / component view

```mermaid
flowchart TB
    MAIN[__main__.py: argument parsing] --> SCAN[scanner.py: file walk, link extraction, anchor index]
    SCAN --> MODEL[models.py: Finding, ScanResult]
    MAIN --> REPORT[report.py: text and JSON output]
    MODEL --> REPORT
    MAIN --> EXIT[exit code mapping]
```

| Component | Responsibility | Technology | Scaling |
|---|---|---|---|
| `__main__.py` | Parse arguments, orchestrate scan, map exit codes | Python 3.11 `argparse` | One process per invocation |
| `models.py` | Immutable `Finding` and `ScanResult` data shapes | Python dataclasses | In memory, O(findings) |
| `scanner.py` | Walk Markdown files, extract links, build heading slugs, produce findings | Python stdlib (`pathlib`, `re`, `urllib.parse`) | Linear in files and links |
| `report.py` | Render text or schema-v1 JSON to stdout | Python stdlib (`json`) | Linear in findings |

## 4. Technology decisions

| ID | Decision | Choice | Alternatives | Rationale |
|---|---|---|---|---|
| ADR-01 | Runtime language | Python 3.11, standard library only | Node.js, Go, Rust | Target users already have Python; zero install dependencies; small codebase |
| ADR-02 | Storage | None; read-only filesystem access | SQLite cache, JSON index | Scans must be stateless and fast; caching adds invalidation risk |
| ADR-03 | Output formats | Text (default) and JSON schema v1 | SARIF, JUnit XML | JSON covers CI and editor use cases without extra dependencies |
| ADR-04 | Distribution | PyPI package with `linkchecker` console script | Standalone binary, Docker image | Lowest friction for Python users and CI |
| ADR-05 | Release auth | GitHub OIDC trusted publishing to PyPI | Long-lived API token | No stored publishing secret; scoped per workflow job |

## 5. Data flow

```mermaid
flowchart LR
    A[CLI arguments] --> B[Resolve scan root]
    B --> C[Walk *.md files]
    C --> D[Skip fenced and inline code]
    D --> E[Extract relative links]
    E --> F[Resolve path and heading anchor]
    F --> G[Finding list]
    G --> H{format}
    H --> I[Text report]
    H --> J[JSON report]
```

Trust boundary: the only untrusted input is the content of Markdown files and the target path argument. Both are treated as data; no Markdown content is executed or passed to a shell.

| Flow | From | To | Data | Transport / encryption |
|---|---|---|---|---|
| DF-01 | Scan root files | Scanner | Markdown text | Local filesystem, read-only |
| DF-02 | Scanner | stdout | Findings text or JSON | Local process stream |
| DF-03 | GitHub Actions release job | PyPI | Built wheel via OIDC token | HTTPS / TLS |

## 6. Security architecture

### 6.1 Authentication and authorization

| Topic | Design |
|---|---|
| User auth | No application login. GitHub and PyPI maintainer accounts require MFA. |
| MFA | Required for all maintainers on GitHub and PyPI; hardware key or authenticator app. |
| Roles / RBAC | Repository admin (2 maintainers) and write access (contributors via pull requests). |
| Service accounts | GitHub Actions release job uses short-lived OIDC token; no long-lived PyPI token stored. |
| Break-glass | Repository owner can revoke OIDC trust and restrict releases; actions logged in GitHub audit log. |

### 6.2 Network and boundary controls

| Control | Design |
|---|---|
| Firewall / security groups | No runtime network surface; CLI makes zero outbound connections |
| Public exposure | None at runtime; source public on GitHub, package public on PyPI |
| Private resources | GitHub repository secrets and environment protection rules |
| Secrets | No application secrets; CI uses `GITHUB_TOKEN` with read-only default permissions and OIDC only in the release job |

### 6.3 Threat model (STRIDE)

| Threat | Scenario | Mitigation | Residual risk |
|---|---|---|---|
| Spoofing | Malicious commit impersonates a maintainer | MFA, branch protection, required reviews | Low |
| Tampering | Malicious release artifact published | OIDC trusted publishing restricted to protected `release` environment | Low |
| Repudiation | Maintainer denies approving a release | GitHub audit log and signed tags | Low |
| Information disclosure | Report leaks absolute paths or secrets | Only repository-relative paths in output; secret scanning in CI | Low |
| Denial of service | Pathological Markdown causes deep recursion or huge memory use | Iterative walk, linear regexes, benchmark gate on 5,000 files | Low |
| Elevation of privilege | Symlink or `..` link reads files outside the scan root | Resolve candidates and reject anything outside the resolved scan root | Low |

## 7. Backup architecture (3-2-1-1-0)

| Rule | Implementation | Storage / location | Media | Encryption | Owner |
|---|---|---|---|---|---|
| 3 copies | Primary GitHub repository, maintainer clone, bare mirror | GitHub, laptop SSD, object storage mirror | — | TLS + disk encryption | Dewi Lestari |
| 2 media types | — | — | SSD + cloud object storage | — | — |
| 1 offsite | Mirror bucket in a second provider/region | Offsite cloud bucket | — | SSE at rest | — |
| 1 immutable/offline | Release archive with object lock retained 180 days plus dated offline archive | Object storage with immutability + offline drive | — | Encrypted archive | — |
| 0 restore errors | Restore drill schedule: monthly, first Monday | Evidence: `docs/evidence/phase-02-backup.txt` | — | — | — |

Access separation: the owner account with production/GitHub admin access cannot delete the immutable mirror bucket; the backup account can write and read backups but cannot push to the repository. Both accounts require MFA.

## 8. Deployment topology

| Environment | Purpose | Hosting | Data | Access |
|---|---|---|---|---|
| Development | Local CLI runs and tests | Maintainer laptop | Synthetic fixtures | Local user |
| Release | Tagged build published to PyPI | GitHub Actions release job | Artifacts only | MFA + OIDC trusted publishing |

There is no hosted staging or production service.

## 9. Observability

| Signal | Tool | Retention | Alerts |
|---|---|---|---|
| Logs | CLI summary and CI job logs | GitHub Actions default (90 days) | CI failure notification |
| Metrics | Runtime printed in the summary line | Not stored | None |
| Traces | Not applicable — single process | — | — |
| Audit log | GitHub audit log for releases and settings | 90 days | Release job failure notification |

## 10. Reliability and failure modes

| Failure | Impact | Mitigation | Recovery |
|---|---|---|---|
| Missing or unreadable target directory | Scan cannot run | Validate argument before walking; exit 2 | Fix path and rerun |
| Malformed Markdown or binary file | Partial scan | Skip non-UTF-8 files with a finding; continue scanning | Fix the reported file |
| PyPI publishing failure | Release delayed | Re-run release workflow from the tag | Re-run job; no data loss |
| Repository loss | Source unavailable | Restore from mirror per DRP | Restore drill procedure |

## 11. Architecture risks

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| AR-01 | Heading slug algorithm drifts from GitHub rendering | False negatives or positives | Implement documented GitHub slug rules and cover them with fixtures |
| AR-02 | Symlink loops during directory walk | Hang or unbounded memory | Do not follow directory symlinks; cap visited paths |
| AR-03 | Single maintainer | Slower response | Documented runbook, backups, ADRs |

## 12. Approval

Reviewer role: Architect. Approved by Dewi Lestari on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] Diagrams render (Mermaid syntax valid)
- [x] Every tech choice has a reason
- [x] Backup table fully maps 3-2-1-1-0
- [x] STRIDE pass completed
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
