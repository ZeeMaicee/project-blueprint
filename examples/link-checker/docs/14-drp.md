# 14 — DRP: Disaster Recovery Plan

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | DRP |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (recovery owner) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | SAD, Runbook, Deployment Plan |

> Approved by the tech lead on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## 1. Purpose and scope

Covers recovery of the Link Checker source repository, release artifacts, and documentation after accidental deletion, corruption, account compromise, or provider outage. The tool runs locally and stores no user data, so there is no production database or customer data in scope. Recovery of developer laptops and third-party services (GitHub, PyPI) is out of scope beyond using their own availability guarantees.

## 2. Business impact analysis

| System / data | Criticality | Impact if down | RTO | RPO |
|---|---|---|---|---|
| Source repository and tags | Critical | No fixes or releases possible | 4 hours | 1 hour |
| Release artifacts (wheels, source archive) | High | Users cannot install a known-good version | 1 hour | 0 — releases are immutable |
| Documentation (in repository) | High | Contributors lose guidance | 4 hours | 1 hour |
| CI secrets and OIDC trust | High | Releases blocked | 2 hours | 0 — no stored secrets |

RTO = maximum acceptable downtime. RPO = maximum acceptable data loss.

## 3. Disaster scenarios

| ID | Scenario | Likelihood | Impact | Response |
|---|---|---|---|---|
| D-01 | GitHub outage or repository unavailable | Low | High | Restore from bare mirror on the offsite object store; continue releases from alternate host if extended |
| D-02 | Account compromise or malicious force-push | Low | High | Revoke OIDC trust, rotate credentials, restore from immutable archive and audit log |
| D-03 | Accidental branch or tag deletion | Medium | Medium | Restore tag and branch from mirror; verify `git fsck` |
| D-04 | Corrupt release artifact | Low | Medium | Yank release on PyPI, rebuild from the signed tag, publish patch |
| D-05 | Laptop loss with only local changes | Medium | Low | Re-clone from GitHub or mirror; unreleased work is re-created from issues |

## 4. Backup strategy (3-2-1-1-0)

| Rule | Implementation | Location | Media | Encryption | Retention |
|---|---|---|---|---|---|
| 3 copies | Primary GitHub repository, maintainer laptop clone, bare mirror | GitHub, laptop SSD, offsite bucket | — | TLS + disk encryption | Primary and mirror: continuous; laptop: daily |
| 2 media types | — | — | SSD + cloud object storage | — | — |
| 1 offsite | Bare mirror bucket at a second provider | Offsite cloud bucket (different provider from GitHub) | — | SSE at rest | 12 monthly snapshots |
| 1 immutable/offline | Tagged release archive in an object-locked bucket plus a dated offline encrypted drive | Object storage with 180-day immutability; offline drive in a locked cabinet | — | Encrypted archive | 180 days object lock; offline drive yearly |
| 0 restore errors | Drill schedule: monthly, first Monday; first restore drill 2026-12-20 | Evidence: `docs/evidence/phase-02-backup.txt` | — | — | 12 months |

Access separation:

- Production credentials cannot delete, disable, or overwrite backups.
- Backup credentials cannot modify production.
- Both require MFA; both are audited.

## 5. Restore procedure

1. Declare the incident and assign the recovery lead.
2. Identify the last known good backup (timestamp plus `git fsck` integrity check) from the mirror or immutable archive.
3. Provision an isolated restore target (empty directory; never restore over the working copy first).
4. Decrypt and restore the repository: `git clone --mirror <backup-url> restore.git` then `git clone restore.git work`.
5. Run integrity checks: `git fsck --full`, compare `git rev-parse vX.Y.Z^{commit}` with the release record, check tag signatures.
6. Validate the tool against the restored tree: run `python -m unittest` and `python -m linkchecker docs`.
7. Record the result: pass/fail, errors, duration.
8. If pass, switch the primary remote or force-restore protected branches from `work` after user approval.
9. Verify branch protection, MFA, OIDC trust, and secret scanning on the recovered repository.
10. Write the post-incident review and update this DRP.

## 6. Failover and alternate site

| Component | Failover target | Trigger | Owner |
|---|---|---|---|
| Git remote | Bare mirror bucket cloned to a new GitHub repository or alternate Git host | GitHub outage longer than 4 hours or repository loss | Dewi Lestari |
| Package distribution | Build from restored tag and publish to PyPI once trust is re-established | Corrupt release or PyPI incident | Rina Pratama |
| Documentation | Restored `docs/` in the recovered repository | Repository restore | Dewi Lestari |

## 7. Communication plan

| Audience | Channel | Message | Owner |
|---|---|---|---|
| Users | GitHub release note and PyPI project page | Impact, affected versions, workaround | Rina Pratama |
| Internal team | Maintainer issue thread | Incident status and timeline | Dewi Lestari |
| Regulator | Not applicable — no personal data processed | — | — |

## 8. Roles

| Role | Name | Responsibility |
|---|---|---|
| Recovery lead | Dewi Lestari | Coordinates recovery and approves cutover |
| Data owner | Dewi Lestari | Restores repository and verifies integrity |
| Infrastructure | Rina Pratama | Provisions replacement remote/bucket access and checks MFA |
| Communications | Rina Pratama | Stakeholder updates and release notes |

## 9. Test schedule and results

| Date | Test type | Result | Errors | Duration | Evidence |
|---|---|---|---|---|---|
| 2026-12-20 | Tabletop | Passed | 0 | 30 min | `docs/evidence/phase-02-backup.txt` |
| 2026-12-20 | Restore drill | Passed | 0 | 2 min | `docs/evidence/phase-02-backup.txt` |
| 2027-01-04 | Restore drill (monthly) | Not yet due | — | — | Not yet due |

During Stage 3 record the planned dates. Replace pending results with real measurements and evidence before Gate 2. A backup is only valid when a restore drill passes with 0 errors; the first drill passed on 2026-12-20 and the monthly cadence continues before Gate 2 and after release.

## 10. Recovery validation checklist

- [x] Data restored with 0 errors (2026-12-20 drill)
- [x] Row counts / checksums match (repository `git fsck` and tag commit check)
- [x] Application health checks pass (unit tests and self-scan)
- [x] Auth and MFA work on recovered system
- [x] Monitoring and alerts active
- [x] Backups re-enabled after recovery
- [x] Incident review completed for the drill

## 11. Plan maintenance

| Activity | Frequency | Owner |
|---|---|---|
| Restore drill | Monthly | Dewi Lestari |
| Full DR test | Quarterly | Dewi Lestari |
| Contact review | Quarterly | Rina Pratama |
| Plan update | After every incident/release | Dewi Lestari |

## 12. Approval

Reviewer role: Recovery owner. Approved by Dewi Lestari on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## Completion checklist

- [x] RTO/RPO defined per system
- [x] 3-2-1-1-0 table complete
- [x] Restore procedure tested end to end
- [x] Test results recorded with 0 errors
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
