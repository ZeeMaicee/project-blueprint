# 02 — PRD: Product Requirement Document

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Document ID | PRD |
| Version | 0.1 |
| Status | Draft |
| Owner | [Fill: product owner] |
| Created | {{DATE}} |
| Last updated | {{DATE}} |
| Related | BRD, SRS, UI/UX Spec |

> **User verification required (before coding).** The user must read and sign off on this document in `docs/00-index.md` §2 before the AI starts coding.

## 1. Product vision

[Fill: one paragraph — what the product is, for whom, and why it wins.]

## 2. Goals and non-goals

### Goals

- [Fill]

### Non-goals (v1)

- [Fill]

## 3. Target users and personas

| Persona | Role | Key need | Pain today |
|---|---|---|---|
| P-01 | [Fill] | [Fill] | [Fill] |
| P-02 | [Fill] | [Fill] | [Fill] |

## 4. User journeys

[Fill: 3–5 short numbered journeys, e.g. "Sign up → create first item → invite team".]

1. [Fill]
2. [Fill]

## 5. User stories

| ID | As a | I want | So that | Priority | Acceptance criteria |
|---|---|---|---|---|---|
| US-01 | [Fill] | [Fill] | [Fill] | Must | [Fill] |
| US-02 | [Fill] | [Fill] | [Fill] | Should | [Fill] |

## 6. Functional requirements

| ID | Requirement | Related BR | Related story | Priority |
|---|---|---|---|---|
| FR-01 | [Fill] | BR-01 | US-01 | Must |
| FR-02 | [Fill] | BR-01 | US-02 | Should |

## 7. Non-functional summary

[Fill: brief summary — full details in SRS section 5.]

| Area | Target |
|---|---|
| Performance | [Fill] |
| Availability | [Fill] |
| Security | MFA, least privilege, 3-2-1-1-0 backups (see SRS/SAD) |
| Scalability | [Fill] |
| Compliance | [Fill] |

## 8. Release scope

| Release | Included features | Target date |
|---|---|---|
| MVP | [Fill] | [Fill] |
| v1.1 | [Fill] | [Fill] |

## 9. Success metrics

| Metric | Baseline | Target | Measured by |
|---|---|---|---|
| [Fill] | [Fill] | [Fill] | [Fill] |

## 10. Dependencies and assumptions

- [Fill]

## 11. Open questions

| ID | Question | Owner | Due |
|---|---|---|---|
| Q-01 | [Fill] | [Fill] | [Fill] |

## 12. Approval

| Role | Name | Date | Decision |
|---|---|---|---|
| Product owner | [Fill] | [Fill] | [Fill] |

## Completion checklist

- [ ] All `[Fill: ...]` placeholders replaced
- [ ] Every user story has acceptance criteria
- [ ] Functional requirements map to BRD IDs
- [ ] Status updated in `00-index.md`
