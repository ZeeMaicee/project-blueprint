# Requirements Quality Checklist — Link Checker

| Field | Value |
|---|---|
| Created | 2026-12-10 |
| Owner | Reviewer (user) |
| Scope | Requirements quality before coding (Gate 1) |
| Related | `docs/00-index.md` §2, `docs/02-prd.md`, `docs/03-srs.md`, `docs/04-sad.md`, `docs/07-ddd.md`, `docs/08-api-spec.md`, `docs/14-drp.md` |

> **Reviewer-owned.** This checklist is a "unit test for the requirements": it checks whether the requirements are written clearly, completely, consistently, and testably — **not** whether the implementation works (that is `docs/11-test-plan.md`).
> Mark `[x]` only when you (the reviewer) confirm the criterion is met. The AI must never tick these boxes for you.
> `[x]` here does not mean implementation is complete.

## How to use

1. Read the referenced documents.
2. Mark `[x]` after checking each item. If it is inapplicable, verify the scope and record the reason in Notes before checking it. Leave failing items unchecked.
3. CHK-004–006, CHK-012–015, CHK-031–033, CHK-040–045, CHK-050–053 and all mandatory controls cannot be waived. Any other unchecked item must be fixed or explicitly waived in `docs/00-index.md` §2.4 before Stage 4 approval and coding starts (Phase 4). The user reviews this checklist in Stage 4 after Stages 1–3 are Approved.

## A. Completeness

- [x] CHK-001 Every business goal (`BR-xx`) maps to at least one functional requirement (`FR-xx`).
- [x] CHK-002 Every functional requirement has a measurable acceptance criterion.
- [x] CHK-003 Out-of-scope items for v1 are listed explicitly.
- [x] CHK-004 User roles/personas are defined and their permissions are distinguishable.
- [x] CHK-005 Non-functional requirements cover performance, availability, security/privacy, observability, and backup/DR with targets.
- [x] CHK-006 Data retention and deletion rules are defined for every sensitive data class.
- [x] CHK-007 Existing design, architecture documents, and code are recorded in `00-index.md` (or marked "None — new project"), with an as-is baseline where they exist.

## B. Clarity and measurability

- [x] CHK-010 Requirements contain no vague adjectives ("fast", "secure", "scalable", "intuitive", "robust") without numeric or observable criteria.
- [x] CHK-011 Numbers have units and thresholds (e.g. "p95 < 300 ms", "RPO ≤ 15 minutes", "retention 90 days").
- [x] CHK-012 No template placeholders, clarification markers, or `TODO` / `TBD` items remain unresolved.
- [x] CHK-013 Every `[ASSUMPTION]` marker and key decision is listed in `docs/00-index.md` §2.4 Decisions to confirm and initialed by the user.
- [x] CHK-014 The verification coverage map in `docs/00-index.md` §2.6 has no unexplained `Pending` rows before coding, and documents required before later stages are identified there.
- [x] CHK-015 Stages 1–3 are Approved in `docs/00-index.md` §2.3 (stage and document rows marked `Verified`), and every assumption/key decision in §2.4 Decisions to confirm is initialed.

## C. Consistency

- [x] CHK-020 The same concept uses one term everywhere (glossary matches usage).
- [x] CHK-021 Tech stack choices match across PRD, SRS, SAD, deployment plan, and `00-index.md`.
- [x] CHK-022 IDs are unique and consistent (`BR-xx`, `FR-xx`, `NFR-xx`, `TC-xx`).
- [x] CHK-023 No conflicting requirements (e.g. different auth methods or retention periods).

## D. Data and contracts

- [x] CHK-030 Every entity in the ERD has a primary key, relationships, and an ownership/classification.
- [x] CHK-031 The database is 3NF/BCNF, or every exception is documented with a reason.
- [x] CHK-032 Every API endpoint defines auth, request/response schema, error format, and rate-limit expectations.
- [x] CHK-033 Input validation rules and data classification exist for every sensitive field.

## E. Security and operations (hard rules)

- [x] CHK-040 Backup architecture maps all five elements of 3-2-1-1-0 in the SAD and DRP.
- [x] CHK-041 RTO/RPO are numeric, and the restore procedure is step-by-step with a drill schedule.
- [x] CHK-042 MFA, least privilege, service vs user account separation, and production vs backup access separation are specified.
- [x] CHK-043 Secret management, rotation, and secret scanning are specified; `.env` is ignored.
- [x] CHK-044 The STRIDE threat model covers trust boundaries and is referenced from the SRS/SAD.
- [x] CHK-045 Rollback and runbook procedures exist for deploy, restore, and credential rotation.

## F. Traceability and completion signals

- [x] CHK-050 Every FR/NFR has a test case in the traceability matrix and at least one phase task.
- [x] CHK-051 Every phase task traces back to a requirement, acceptance criterion, or security check.
- [x] CHK-052 Acceptance criteria are independently testable and have an obvious verification method.
- [x] CHK-053 Open questions (`Q-xx`) have an owner and due date; none block the start of coding.

## G. UI/UX and web launch (mark N/A if the project has no UI)

- [x] CHK-060 Every screen and state (loading, empty, error, success, 404) is specified.
- [x] CHK-061 Accessibility target (WCAG 2.2 AA), contrast rules, alt-text rules, and responsive breakpoints are defined.
- [x] CHK-062 Design tokens (color, typography, spacing) and the component inventory are defined.
- [x] CHK-063 Every web page has one primary goal and specific primary CTA copy; contact channel placement and real social proof (source + permission) are defined, or marked N/A.
- [x] CHK-064 Form fields (necessary only), required markers, validation/error messages, and submission confirmation content are specified.
- [x] CHK-065 Privacy policy scope (forms, analytics, newsletter data; purpose; retention; contact) and links are defined for every data-collecting page.
- [x] CHK-066 Unique page titles, meta descriptions, Open Graph images, favicon, and image alt-text rules are defined, or marked N/A for internal-only UIs.
- [x] CHK-067 Analytics tool, traffic-source/exit-page reporting, conversion events, consent approach, and privacy disclosure are defined, or the gap is explicitly accepted.
- [x] CHK-068 Mobile real-device checks, cross-browser/device compatibility matrix, robots.txt/noindex rules, and sitemap submission are defined (or N/A for non-web projects).
- [x] CHK-069 Existing design system/brand assets are recorded in `09-uiux-spec.md` §9 and reused as the visual source of truth, with contrast findings recorded (or marked "None — new design").

## Findings

| Item | Finding | Decision |
|---|---|---|
| CHK-060 to CHK-069 | Web launch and UI checks | N/A — no web UI; CLI-only project |

## Reviewer sign-off

| Field | Value |
|---|---|
| Reviewed by | Rina Pratama |
| Date | 2026-12-14 |
| Waived items (record the CHK IDs and reason in `docs/00-index.md` §2.4) | None — CHK-060 to CHK-069 are N/A because the CLI has no UI; noted in Findings |

<!-- project-blueprint: v1.14.0 -->
