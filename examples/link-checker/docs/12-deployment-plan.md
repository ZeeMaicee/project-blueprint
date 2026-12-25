# 12 — Deployment Plan

| Field | Value |
|---|---|
| Project | Link Checker |
| Document ID | DEPLOY |
| Version | 1.0 |
| Status | Approved |
| Owner | Dewi Lestari (release owner) |
| Created | 2026-12-10 |
| Last updated | 2026-12-20 |
| Related | Test Plan, Runbook, DRP, Security Gates |

> Approved by the tech lead on 2026-12-14; recorded in `docs/00-index.md` §2.3. Implementation phases are complete; Gate 2 (release) and Gate 3 (post-release verification) remain separate and are still `Not started` in `docs/00-index.md` §5.

## 1. Environments

| Environment | Hosting | URL | Data | Access |
|---|---|---|---|---|
| Development | Local terminal | — | Synthetic fixtures | Local user |
| Release | GitHub Actions + PyPI | `https://pypi.org/project/linkchecker/` | Built wheel only | MFA + OIDC trusted publishing |

There is no hosted staging or production service.

## 2. Release strategy

| Item | Value |
|---|---|
| Strategy | Tag-driven immutable release; publish from a protected `release` environment |
| Window | Any weekday during maintainer hours; tag after CI is green |
| Freeze periods | None |
| Feature flags | None — CLI flags are the only toggles (`--format`, `--quiet`) |

## 3. CI/CD pipeline

| Stage | Tool | Gate |
|---|---|---|
| Lint + typecheck | `python -m compileall`, `python -m unittest` | Must pass |
| Unit + integration tests | `python -m unittest discover` | Must pass |
| SAST + dependency + secret scan | `gitleaks`, dependency check in `tests/test_contract.py` | No critical/high; 0 secrets |
| Build + artifact check | `python -m build`, `twine check dist/*` | Must pass |
| Publish package | GitHub Actions release job with PyPI OIDC trusted publishing | Manual environment approval + Gate 2 |
| Smoke tests | `python -m linkchecker --help` and self-scan on a fresh install | Must pass |
| Post-release checks | Install pinned version from PyPI and run self-scan | Gate 3 |

## 4. Pre-deploy checklist

- [ ] Gate 2 in `docs/00-index.md` §5 fully passed and signed
- [ ] Backup taken before release and verified (source mirror + immutable archive)
- [ ] Restore drill evidence within the last 30 days
- [ ] Version bump and changelog reviewed; no database migrations apply
- [ ] Rollback plan tested (yank release + publish previous tag)
- [ ] Maintainers notified
- [ ] CI status, secret scanning, and branch protection active
- [ ] Web launch checklist `docs/checklists/web-launch.md` complete with evidence (`WR-01`) when the project has a web UI; N/A recorded otherwise (`N/A — no web UI`)
- [ ] `robots.txt` and `noindex` checked: N/A — no web UI
- [ ] Sitemap contains only indexable URLs and is submitted to Google Search Console or equivalent: N/A — no web UI
- [ ] Analytics installed, consent/privacy disclosure matches SRS: N/A — no web UI, no analytics
- [ ] Page titles, meta descriptions, Open Graph images, favicon, and privacy policy links verified: N/A — no web UI

## 5. Deployment steps

| Step | Action | Owner | Verification |
|---|---|---|---|
| 1 | Record pre-release backup and mirror sync | Dewi Lestari | `docs/evidence/phase-02-backup.txt` updated |
| 2 | Confirm `VERSION`, changelog, and tag `vX.Y.Z` | Dewi Lestari | Tag points at green CI commit |
| 3 | Approve the GitHub `release` environment job | Rina Pratama | OIDC publish job succeeds |
| 4 | Smoke test the published package in a clean virtual environment | Dewi Lestari | `linkchecker --help` and self-scan exit 0 |
| 5 | Verify checksums and release notes on GitHub | Rina Pratama | Release assets match the tag |
| 6 | Announce release in the project channel | Rina Pratama | Release note posted |

## 6. Database migrations

No database or schema migrations apply. JSON report schema changes use the `schema_version` field and an additive rollout; see `07-ddd.md` §8.

| Migration | Type | Lock risk | Rollback |
|---|---|---|---|
| None — no database | N/A | None | N/A |

Destructive migrations require a backup and explicit approval.

## 7. Smoke tests

| ID | Check | Expected |
|---|---|---|
| ST-01 | `python -m linkchecker --help` | Exit 0; flags listed |
| ST-02 | Self-scan this project's `docs/` | Exit 0; zero findings |
| ST-03 | Scan a fixture with one broken link | Exit 1; one finding with file and line |
| ST-04 | `--format json` on the fixture | Exit 1; valid schema-v1 JSON |

## 8. Rollback plan

| Trigger | Action | Owner | Time target |
|---|---|---|---|
| Smoke test fails after publish | Yank the release on PyPI and mark the tag pre-release | Dewi Lestari | 15 minutes |
| Wrong artifact or metadata | Publish the previous tag's wheel after verification | Dewi Lestari | 30 minutes |
| Install regression reported | Yank release, open incident, publish patch | Rina Pratama | 1 business day |

## 9. Post-deploy verification

- [ ] Gate 3 in `docs/00-index.md` §5 passed
- [ ] Release failure notification delivered to maintainers
- [ ] CI and release job logs available for the tag
- [ ] No unexpected install issue reported for 30 minutes
- [ ] Runbook and DRP updated with this release
- [ ] Production `robots.txt` and sitemap reachable; N/A — no web UI
- [ ] Analytics receiving traffic; N/A — no web UI, no analytics
- [ ] Shared-link preview, favicon, and privacy policy verified live; N/A — no web UI
- [ ] Real-device mobile smoke check; N/A — no web UI

## 10. Web launch record (if the project has a web UI)

| Item | Value |
|---|---|
| Applicability | N/A — no web UI |
| `WL-01`–`WL-20` result | N/A — no web UI |
| Waivers (ID, owner, expiry) | None |
| Evidence summary | N/A — no web UI |
| Post-deploy re-check (`PD-09`) | N/A — no web UI |

## 11. Communication

| Audience | Channel | When | Owner |
|---|---|---|---|
| Maintainers | GitHub release notification | Before and after publish | Rina Pratama |
| Contributors | Release notes on GitHub | At publish | Rina Pratama |
| Users | PyPI project page | At publish | Dewi Lestari |

## 12. Approval

Reviewer role: Release owner. Approved by Dewi Lestari on 2026-12-14; recorded in `docs/00-index.md` §2.3.

## Completion checklist

During Stage 3 specify the checks and owners. Attach evidence and complete these items at Gate 2. Record live results after deployment at Gate 3.

- [ ] Gate 2 evidence attached
- [ ] Rollback tested
- [x] Post-deploy checks defined
- [x] Web launch checklist passed or N/A recorded (`WR-01`)
- [x] Status updated in `00-index.md`

<!-- project-blueprint: v1.14.0 -->
