# Requirements Quality Checklist — {{PROJECT_NAME}}

| Field | Value |
|---|---|
| Created | {{DATE}} |
| Owner | Reviewer (user) |
| Scope | Requirements quality before coding (Gate 1) |
| Related | `docs/00-index.md` §2, `docs/02-prd.md`, `docs/03-srs.md`, `docs/04-sad.md`, `docs/07-ddd.md`, `docs/08-api-spec.md`, `docs/14-drp.md` |

> **Reviewer-owned.** This checklist is a "unit test for the requirements": it checks whether the requirements are written clearly, completely, consistently, and testably — **not** whether the implementation works (that is `docs/11-test-plan.md`).
> Mark `[x]` only when you (the reviewer) confirm the criterion is met. The AI must never tick these boxes for you.
> `[x]` here does not mean implementation is complete.

## How to use

1. Read the referenced documents.
2. For each item, mark `[x]` if satisfied; leave `[ ]` if not, and write the finding in the Notes section.
3. Any unchecked item must be fixed or explicitly waived in `docs/00-index.md` §2.4 before coding starts (Phase 4).

## A. Completeness

- [ ] CHK-001 Every business goal (`BR-xx`) maps to at least one functional requirement (`FR-xx`).
- [ ] CHK-002 Every functional requirement has a measurable acceptance criterion.
- [ ] CHK-003 Out-of-scope items for v1 are listed explicitly.
- [ ] CHK-004 User roles/personas are defined and their permissions are distinguishable.
- [ ] CHK-005 Non-functional requirements cover performance, availability, security/privacy, observability, and backup/DR with targets.
- [ ] CHK-006 Data retention and deletion rules are defined for every sensitive data class.

## B. Clarity and measurability

- [ ] CHK-010 Requirements contain no vague adjectives ("fast", "secure", "scalable", "intuitive", "robust") without numeric or observable criteria.
- [ ] CHK-011 Numbers have units and thresholds (e.g. "p95 < 300 ms", "RPO ≤ 15 minutes", "retention 90 days").
- [ ] CHK-012 No template placeholders, clarification markers, or `TODO` / `TBD` items remain unresolved.
- [ ] CHK-013 Every assumption is written as an assumption marker or in the assumptions section and was reviewed.

## C. Consistency

- [ ] CHK-020 The same concept uses one term everywhere (glossary matches usage).
- [ ] CHK-021 Tech stack choices match across PRD, SRS, SAD, deployment plan, and `00-index.md`.
- [ ] CHK-022 IDs are unique and consistent (`BR-xx`, `FR-xx`, `NFR-xx`, `TC-xx`).
- [ ] CHK-023 No conflicting requirements (e.g. different auth methods or retention periods).

## D. Data and contracts

- [ ] CHK-030 Every entity in the ERD has a primary key, relationships, and an ownership/classification.
- [ ] CHK-031 The database is 3NF/BCNF, or every exception is documented with a reason.
- [ ] CHK-032 Every API endpoint defines auth, request/response schema, error format, and rate-limit expectations.
- [ ] CHK-033 Input validation rules and data classification exist for every sensitive field.

## E. Security and operations (hard rules)

- [ ] CHK-040 Backup architecture maps all five elements of 3-2-1-1-0 in the SAD and DRP.
- [ ] CHK-041 RTO/RPO are numeric, and the restore procedure is step-by-step with a drill schedule.
- [ ] CHK-042 MFA, least privilege, service vs user account separation, and production vs backup access separation are specified.
- [ ] CHK-043 Secret management, rotation, and secret scanning are specified; `.env` is ignored.
- [ ] CHK-044 The STRIDE threat model covers trust boundaries and is referenced from the SRS/SAD.
- [ ] CHK-045 Rollback and runbook procedures exist for deploy, restore, and credential rotation.

## F. Traceability and completion signals

- [ ] CHK-050 Every FR/NFR has a test case in the traceability matrix and at least one phase task.
- [ ] CHK-051 Every phase task traces back to a requirement, acceptance criterion, or security check.
- [ ] CHK-052 Acceptance criteria are independently testable and have an obvious verification method.
- [ ] CHK-053 Open questions (`Q-xx`) have an owner and due date; none block the start of coding.

## G. UI/UX (mark N/A if the project has no UI)

- [ ] CHK-060 Every screen and state (loading, empty, error, success) is specified.
- [ ] CHK-061 Accessibility target (WCAG 2.2 AA) and responsive breakpoints are defined.
- [ ] CHK-062 Design tokens (color, typography, spacing) and the component inventory are defined.

## Findings

| Item | Finding | Decision |
|---|---|---|
| | | |
| | | |

## Reviewer sign-off

| Field | Value |
|---|---|
| Reviewed by | |
| Date | |
| Waived items (record the CHK IDs and reason in `docs/00-index.md` §2.4) | |
