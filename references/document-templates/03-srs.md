# 03 — SRS: Software Requirement Specification

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Document ID | SRS |
| Version | 0.1 |
| Status | Draft |
| Owner | [Fill] |
| Created | {{DATE}} |
| Last updated | {{DATE}} |
| Related | PRD, SAD, API Spec, Test Plan |

> **User verification required (before coding).** The user must read and sign off on this document in `docs/00-index.md` §2 before the AI starts coding.

## 1. Introduction

### 1.1 Purpose

[Fill]

### 1.2 Scope

[Fill: what this system does and does not do.]

### 1.3 Definitions

| Term | Definition |
|---|---|
| [Fill] | [Fill] |

## 2. Overall description

[Fill: product perspective, users, operating environment, constraints.]

## 3. Functional requirements (detailed)

Repeat this block for each FR from the PRD.

### FR-01 — [Name]

| Field | Value |
|---|---|
| Priority | Must |
| Related | BR-01, US-01 |
| Preconditions | [Fill] |
| Main flow | 1. [Fill] 2. [Fill] |
| Alternative flows | [Fill] |
| Postconditions | [Fill] |
| Validation rules | [Fill] |
| Error handling | [Fill] |

## 4. Use cases

| ID | Actor | Use case | Related FR |
|---|---|---|---|
| UC-01 | [Fill] | [Fill] | FR-01 |

## 5. Non-functional requirements

| ID | Category | Requirement | Target / measure | Verification |
|---|---|---|---|---|
| NFR-01 | Performance | [Fill: e.g. p95 < 300 ms] | [Fill] | Load test |
| NFR-02 | Availability | [Fill: e.g. 99.9% monthly] | [Fill] | Monitoring |
| NFR-03 | Security | MFA for privileged accounts | Enforced | Audit |
| NFR-04 | Security | Secrets never in git; secret scanning in CI | 0 findings | CI log |
| NFR-05 | Security | Least privilege, separate service/user accounts | Documented + enforced | IAM review |
| NFR-06 | Security | Backups follow 3-2-1-1-0; restore test 0 errors | Drill passed | DRP log |
| NFR-07 | Security | Input validation, parameterized queries | All inputs | Code review |
| NFR-08 | Privacy | PII minimized, encrypted, redacted from logs | [Fill] | Review |
| NFR-09 | Scalability | [Fill] | [Fill] | Load test |
| NFR-10 | Usability | [Fill] | [Fill] | UAT |
| NFR-11 | Maintainability | [Fill] | [Fill] | Review |
| NFR-12 | Compliance | [Fill: e.g. UU PDP] | [Fill] | Audit |

## 6. External interfaces

| Interface | Type | Description | Owner |
|---|---|---|---|
| [Fill] | API / UI / hardware / storage | [Fill] | [Fill] |

## 7. Data requirements

| Data entity | Classification | Source | Retention | Notes |
|---|---|---|---|---|
| [Fill] | Public / Internal / Confidential / Restricted | [Fill] | [Fill] | [Fill] |

## 8. Constraints and assumptions

- [Fill]

## 9. Acceptance criteria

[Fill: system-level criteria for acceptance.]

## 10. Traceability matrix

| BR | FR | NFR | Test case |
|---|---|---|---|
| BR-01 | FR-01 | NFR-01 | TC-01 |

## 11. Approval

| Role | Name | Date | Decision |
|---|---|---|---|
| Tech lead | [Fill] | [Fill] | [Fill] |

## Completion checklist

- [ ] All `[Fill: ...]` placeholders replaced
- [ ] Every FR has a detailed block with flows and errors
- [ ] Security and privacy NFRs are explicit and measurable
- [ ] Traceability matrix complete
- [ ] Status updated in `00-index.md`
