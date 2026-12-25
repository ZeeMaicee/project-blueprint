# 07 — DDD: Database Design Document

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | DDD |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (tech lead) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | SRS, SAD |

> Approved by the tech lead on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## 1. Overview

Link Checker has no database or persistent store (ADR-02). This document records the logical data model used in memory and emitted in the JSON report, so the shape stays normalized and stable across releases. The JSON report is the only persisted artifact and is written by the caller, not by the tool.

| Item | Value |
|---|---|
| Engine | None — in-memory model; optional JSON report file |
| Hosting | Local process only |
| ORM / query layer | Python dataclasses in `src/linkchecker/models.py` |
| Expected size (year 1) | One report per scan: up to about 20,000 findings for 5,000 files |
| Growth estimate | Linear in files scanned; no stored data |

## 2. ERD

```mermaid
erDiagram
    SCAN ||--o{ DOCUMENT : visits
    DOCUMENT ||--o{ LINK : contains
    LINK ||--o| FINDING : produces
    SCAN ||--o{ FINDING : reports

    SCAN {
        string schema_version PK
        string root
        int files_scanned
        int findings_count
    }
    DOCUMENT {
        string file PK
        int lines
    }
    LINK {
        string file FK
        int line
        string target
        string kind
    }
    FINDING {
        string file FK
        int line
        string target
        string reason
    }
```

Every entity exists only for the lifetime of a scan, except `SCAN`, `DOCUMENT` (implicitly via `file` keys), and `FINDING`, which are serialized in the JSON report. `LINK` is transient and is not serialized.

## 3. Tables

The "tables" below are the JSON report object and its arrays. Keys are camelCase in the report and shown here as logical columns.

### 3.1 `scan` (report root object)

| Column | Type | Null | Default | Constraints | Classification |
|---|---|---|---|---|---|
| schema_version | integer | No | 1 | CHECK (schema_version = 1) | Internal |
| root | string | No | — | Repository-relative or basename of the scan root | Internal |
| summary | object | No | — | `{files_scanned, links_checked, findings}` | Internal |
| findings | array | No | `[]` | Items match `finding` | Internal |

### 3.2 `finding`

| Column | Type | Null | Default | Constraints | Classification |
|---|---|---|---|---|---|
| file | string | No | — | Relative path from the scan root, no `..` | Internal |
| line | integer | No | — | >= 1 | Internal |
| target | string | No | — | Raw link destination as written | Internal |
| reason | string | No | — | One of `missing_file`, `missing_anchor`, `outside_root`, `unreadable_file` | Internal |

### 3.3 `link` (in-memory only)

| Column | Type | Null | Default | Constraints | Classification |
|---|---|---|---|---|---|
| file | string | No | — | FK to `document.file` | Internal |
| line | integer | No | — | >= 1 | Internal |
| target | string | No | — | Link destination | Internal |
| kind | string | No | — | `relative`, `anchor`, `external`, `ignored` | Internal |

## 4. Relationships

| From | To | Cardinality | On delete | Notes |
|---|---|---|---|---|
| scan | finding | 1:N | n/a — in memory | A scan owns its findings |
| document | link | 1:N | n/a — in memory | Each link belongs to one Markdown file |
| link | finding | 1:0..1 | n/a — in memory | A broken link produces at most one finding |

## 5. Normalization analysis

| Table | Current form | Target | Justification |
|---|---|---|---|
| scan | 3NF | 3NF | Single root object; summary counts are derived at render time, not stored independently in memory |
| finding | 3NF | 3NF | Non-key attributes depend on the finding key (`file`, `line`, `target`) only |
| link | 3NF | 3NF | Depends on the owning document and line; no repeated groups |

### Denormalization log

| Table/column | Denormalized? | Reason | Consistency safeguard |
|---|---|---|---|
| scan.summary | Yes, in the JSON report | CI consumers need counts without recomputing | Computed once from the findings array immediately before serialization |

Rules: 3NF minimum, BCNF where practical. Every denormalized field needs a reason and a consistency plan.

## 6. Indexes

| Table | Index | Columns | Type | Purpose |
|---|---|---|---|---|
| heading anchor map | slug index | (file, slug) | dict | O(1) anchor lookup during scan |
| finding list | append-only | — | list | Stable ordering by file, then line |

## 7. Constraints and integrity

| Rule | Implementation |
|---|---|
| Report file paths stay inside the scan root | Scanner resolves each candidate and emits `outside_root` otherwise |
| Finding line is positive | Scanner only records 1-based line numbers |
| `reason` uses a fixed set | `FindingReason` enum in `src/linkchecker/models.py` |
| JSON is valid UTF-8 | `json.dumps` with `ensure_ascii=False`, stdout encoded as UTF-8 |

## 8. Migrations

| Tool | None — JSON schema version field |
|---|---|
| Strategy | Versioned, additive schema changes; `schema_version` increments on breaking changes |
| Rollback | Consumers pin to `schema_version`; older versions remain supported for one minor release |
| Locking impact | None — no database |

## 9. Retention and archival

| Data | Retention | Archive target | Deletion method |
|---|---|---|---|
| Scan findings | Process lifetime; never stored by the tool | Optional caller-written JSON report | Not applicable |
| CI job logs | GitHub Actions default 90 days | GitHub artifact storage | Automatic expiry |

## 10. Encryption and access

| Item | Design |
|---|---|
| At rest | Caller's filesystem or CI artifact encryption; the tool stores nothing |
| In transit | N/A — no network transfer at runtime |
| App DB user | N/A — no database |
| Admin DB user | N/A — no database |
| Backups | Source and release archives encrypted per DRP (3-2-1-1-0) |

## 11. Seed and test data

Tests build temporary directories under `tests/` with synthetic Markdown fixtures (broken link, missing file, duplicate headings, fenced code) and never read real documentation or personal data.

## 12. Approval

Reviewer role: Data owner. Approved by Dewi Lestari on 2026-12-12; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] ERD matches the table definitions
- [x] Every table is at least 3NF or the exception is documented
- [x] Constraints, indexes, and retention are defined
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
