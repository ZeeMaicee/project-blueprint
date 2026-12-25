# 13 — Operations Runbook

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | RUNBOOK |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (operations owner) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | Deployment Plan, DRP, SAD |

> Approved by the tech lead on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## 1. Service overview

| Item | Value |
|---|---|
| Service | Link Checker CLI and release pipeline |
| Purpose | Offline Markdown link and anchor checker for maintainers and CI |
| Repository | `link-checker` on GitHub (public) |
| Environments | Local developer machines, GitHub Actions CI, GitHub Actions release environment |
| On-call | Maintainer rotation (currently Rina Pratama and Dewi Lestari) |

## 2. Contacts and escalation

| Level | Role | Contact | Hours |
|---|---|---|---|
| L1 | Release maintainer | Rina Pratama — release triage issue label | Weekdays 09:00–17:00 WIB |
| L2 | Tech lead | Dewi Lestari — repository admin | Weekdays 09:00–17:00 WIB, on-call for failed releases |
| Vendor | GitHub Support / PyPI support | Support portals | Business hours, vendor SLA |

## 3. Access and accounts

| Account | Type (user/service) | Purpose | Scope | Rotation |
|---|---|---|---|---|
| Maintainer GitHub account (Rina, Dewi) | User | Review, approve releases | Repository admin | MFA; password rotated on suspicion |
| Maintainer PyPI account (Rina, Dewi) | User | Release owner, yank releases | PyPI project maintainer | MFA; password rotated on suspicion |
| `release` workflow job | Service (OIDC) | Build and publish tagged releases | Short-lived PyPI trusted-publisher token | Per job, no stored secret |

Rules: service accounts are non-interactive and least-privilege; production and backup access are separate; MFA is required everywhere.

## 4. Dashboards and alerts

| Signal | Dashboard / alert | Threshold | Owner | Action |
|---|---|---|---|---|
| CI test failure | GitHub Actions notification | Any failure on `master` or a PR | Dewi Lestari | Triage, fix or revert the commit |
| Release job failure | GitHub Actions notification | Any failure in the `release` environment | Dewi Lestari | Follow rollback or re-run steps |
| Secret scan finding | `gitleaks` job failure | Any finding | Rina Pratama | Rotate exposed value, remove history, re-scan |
| Dependency change | `tests/test_contract.py` failure | Any runtime dependency added | Dewi Lestari | Reject dependency or approve ADR change |
| Backup failure | Manual check of mirror sync log | Any missed sync or failed `git fsck` | Dewi Lestari | Re-run sync; restore from another copy |
| Certificate expiry | PyPI/GitHub managed TLS | Managed by provider | — | Provider handles renewal |

## 5. Routine procedures

### 5.1 Deploy

1. Follow `docs/12-deployment-plan.md` §5: confirm green CI, bump version and changelog, push tag `vX.Y.Z`, approve the protected `release` environment job, then smoke test the published package.

### 5.2 Rollback

1. Yank the release on PyPI (`Manage → Releases → Yank`) and mark the GitHub release as pre-release.
2. Verify the previous version still installs and passes the self-scan.
3. If code is wrong, revert the commit on `master`, add a failing regression test, and publish a patch release.

### 5.3 Restart a service

1. Not applicable — there is no hosted service. Re-run the local CLI or the CI job.

### 5.4 Scale up/down

1. Not applicable — the CLI is a single local process with no server fleet.

### 5.5 Rotate a secret

1. There are no stored application secrets. If a GitHub or PyPI credential is suspected compromised: revoke sessions, rotate the password, re-enroll MFA, review the GitHub audit log, and revoke the OIDC trusted publisher until verified.

### 5.6 Rotate TLS certificate

1. Not applicable — GitHub and PyPI terminate TLS for their services; local runs use no network.

### 5.7 Provision or revoke a user

1. Request via issue → approval by two maintainers → assign the least role (write for contributors, admin for maintainers) → require MFA enrollment → record in the access log → remove access on offboarding and revoke sessions.

### 5.8 Verify backups

1. Confirm the primary GitHub repository, laptop clone, bare mirror, and immutable release archive exist and are readable.
2. Run `git fsck --full` on the mirror and compare `git rev-parse HEAD` with the latest release tag.

### 5.9 Restore drill

1. Follow `docs/14-drp.md` §5; restore the mirror into an empty directory, verify `git fsck` returns 0 errors and the latest tag matches, record date and result in `docs/14-drp.md` §9 and the backup evidence file.

## 6. Incident response

| Step | Action |
|---|---|
| 1. Detect | CI/release alert, secret scan finding, or user report |
| 2. Triage | Severity, affected versions, security impact |
| 3. Contain | Yank the release, revoke compromised credentials, disable the release environment |
| 4. Eradicate | Fix root cause on a branch with a regression test |
| 5. Recover | Publish a patch release and restore any affected backup copy |
| 6. Review | Post-incident review within 3 business days |

Severity: SEV1 outage/data loss, SEV2 major degradation, SEV3 minor, SEV4 cosmetic. For a local CLI, SEV1 means a compromised release or lost repository; SEV2 means a broken published package.

## 7. Maintenance windows

| Window | Frequency | Notice | Owner |
|---|---|---|---|
| Release window | As needed, weekdays 09:00–17:00 WIB | 1 business day in release issue | Rina Pratama |
| Monthly restore drill | First Monday of each month | 1 day in maintainer calendar | Dewi Lestari |

## 8. SLAs

| Metric | Target |
|---|---|
| Availability | No runtime service; best-effort OSS maintenance |
| Response time | 3 business days for issues, 1 business day for security reports |
| Recovery time (RTO) | 4 hours for repository restore |
| Data loss (RPO) | 1 hour for repository changes; 0 for released tags |

## 9. Known issues

| ID | Issue | Workaround | Status |
|---|---|---|---|
| KI-01 | Setext-style headings are not indexed as anchors | Use ATX headings (`#`) | Open — documented in README limitations |
| KI-02 | External HTTP(S) links are ignored | Use a separate online checker when needed | Closed — out of scope by design |

## 10. Change log

| Date | Change | By |
|---|---|---|
| 2026-12-10 | Initial draft | Project Blueprint |
| 2026-12-20 | Release and restore procedures verified against phase 02 evidence | Dewi Lestari |

## Completion checklist

- [x] Every procedure is copy-pasteable and tested
- [x] Contacts and escalation current
- [x] Backup verification and restore drill documented
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
