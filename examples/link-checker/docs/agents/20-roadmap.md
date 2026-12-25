# 20 — Roadmap

| Field | Value |
|---|---|
| Project | Link Checker |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Approved |
| Created | 2026-12-10 |
| Related | Phase tracker, phases |

## 1. Milestones

| Milestone | Target date | Status | Owner |
|---|---|---|---|
| M1 — Scanner and CLI | 2026-12-16 | Done | Dewi Lestari |
| M2 — JSON report and packaging | 2026-12-20 | Done | Dewi Lestari |
| M3 — Release security and backup checks | 2026-12-20 | Done | Dewi Lestari |
| M4 — Launch review | 2027-01-08 | Not started | Rina Pratama |

## 2. Phase mapping

| Phase | Milestone | Goal | Status | File |
|---|---|---|---|---|
| 01 | M1 | CLI foundation and Markdown scanner | Done | `docs/phases/phase-01-scanner.md` |
| 02 | M2 | JSON report, packaging, security and backup checks | Done | `docs/phases/phase-02-report-release.md` |

Two phases were planned instead of the generic template: the tool has no database, auth, or hosted service. Gate 2 (release) and Gate 3 (post-release) remain separate steps in `docs/00-index.md` §5.

## 3. Status values

`Not started` → `In progress` → `Blocked` → `Done`

## 4. Rules

- Update after every phase.
- Phase 01 is blocked until all four stages in `docs/00-index.md` §2.3 are Approved, §2.4 Decisions to confirm are initialed, §2.6 has no unexplained `Pending` rows, and execution readiness (`G1-14`) is confirmed in §2.5.
- Do not reorder phases without updating dependencies and the tracker.
- Hardening, backup, and observability are never "after launch".
- Keep dates realistic; record slippage and the reason.

## 5. Change log

| Date | Change | By |
|---|---|---|
| 2026-12-10 | Initial roadmap | Project Blueprint |
| 2026-12-20 | Phases 01 and 02 complete; updated statuses | Dewi Lestari |

<!-- project-blueprint: v1.14.0 -->
