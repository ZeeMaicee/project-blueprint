# 11 — Test Plan

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Document ID | TEST |
| Version | 0.1 |
| Status | Draft |
| Owner | [Fill: QA lead] |
| Created | {{DATE}} |
| Last updated | {{DATE}} |
| Related | SRS, TDD, Deployment Plan |

> **User verification required (before QA).** The user must read and sign off on this document in `docs/00-index.md` §2 before QA execution starts.

## 1. Scope

[Fill: what is tested and what is explicitly not.]

## 2. Test strategy

| Level | Scope | Tool | When |
|---|---|---|---|
| Unit | Functions/components | [Fill] | Every commit |
| Integration | API + DB | [Fill] | Every PR |
| E2E | Critical journeys | [Fill] | Pre-deploy |
| Security | SAST/DAST/deps/secrets | [Fill] | Every PR + pre-deploy |
| Performance | [Fill] | [Fill] | Pre-release |
| UAT | Business acceptance | Manual | Pre-release |

## 3. Environments

| Environment | URL | Data | Access |
|---|---|---|---|
| Development | [Fill] | Synthetic | [Fill] |
| Staging | [Fill] | Anonymized | MFA |
| Production | [Fill] | Real | MFA + least privilege |

## 4. Test data

- No production PII in dev/staging.
- Seed data script: [Fill]
- Data reset procedure: [Fill]

## 5. Entry and exit criteria

### Entry

- [ ] Build deployed to test environment
- [ ] Migrations applied
- [ ] Test data ready

### Exit

- [ ] All Must-priority test cases pass
- [ ] No open critical/high defects
- [ ] Security scans clean or accepted
- [ ] Restore drill passed (0 errors)
- [ ] Gate 2 evidence recorded

## 6. Test cases

| ID | Requirement | Scenario | Steps | Expected | Priority | Result |
|---|---|---|---|---|---|---|
| TC-01 | FR-01 | Happy path | [Fill] | [Fill] | Must | Not run |
| TC-02 | FR-01 | Invalid input | [Fill] | [Fill] | Must | Not run |
| TC-03 | NFR-03 | MFA enforced | [Fill] | [Fill] | Must | Not run |

## 7. Security testing

| Test | Tool / method | Frequency | Pass criteria |
|---|---|---|---|
| SAST | [Fill] | Every PR | No critical/high |
| Dependency audit | [Fill] | Every PR | No critical/high |
| Secret scan | [Fill] | Every PR | 0 findings |
| DAST | [Fill] | Pre-deploy | No critical/high |
| AuthZ tests | Manual/automated | Pre-deploy | No privilege bypass |
| Rate limit test | [Fill] | Pre-deploy | 429 as designed |

## 8. Backup restore test

| Item | Value |
|---|---|
| Frequency | At least monthly |
| Procedure | See DRP restore section |
| Pass criteria | Restored data matches, 0 errors |
| Evidence | Log + screenshot + date |

## 9. Defect management

| Severity | Definition | Response |
|---|---|---|
| Critical | Data loss, auth bypass, outage | Fix before release |
| High | Major feature broken | Fix before release |
| Medium | Workaround exists | Schedule |
| Low | Cosmetic | Backlog |

## 10. Schedule and roles

| Activity | Owner | Start | End |
|---|---|---|---|
| [Fill] | [Fill] | [Fill] | [Fill] |

## 11. Approval

| Role | Name | Date | Decision |
|---|---|---|---|
| QA lead | [Fill] | [Fill] | [Fill] |

## Completion checklist

- [ ] Must-priority requirements have test cases
- [ ] Security and restore tests included
- [ ] Exit criteria match Gate 2
- [ ] Status updated in `00-index.md`
