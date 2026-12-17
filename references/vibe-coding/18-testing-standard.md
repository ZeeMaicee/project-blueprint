# 18 — Testing Standard

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Related | Test Plan (`docs/11-test-plan.md`) |

## 1. Levels and targets

| Level | Scope | Tool | Target |
|---|---|---|---|
| Unit | Functions/components | [Fill] | [Fill: e.g. 80% critical paths] |
| Integration | API + DB | [Fill] | All endpoints |
| E2E | Critical journeys | [Fill] | Login + core flows |
| Security | Authz, input, secrets | [Fill] | Every release |
| Performance | Key endpoints | [Fill] | [Fill] |

## 2. Test rules

- Every change ships with tests.
- Regression test for every fixed defect.
- Tests are deterministic; no sleeps unless unavoidable.
- No production PII in fixtures.
- One behavior per test; clear arrange/act/assert.
- Test names describe behavior, not implementation.
- Never skip or delete a failing test to make CI pass.

## 3. Commands

| Task | Command |
|---|---|
| Unit tests | [Fill] |
| Integration tests | [Fill] |
| E2E tests | [Fill] |
| Coverage | [Fill] |
| Lint | [Fill] |

## 4. Fixtures and data

| Item | Rule |
|---|---|
| Factories | [Fill] |
| Seed data | Synthetic only |
| Reset | [Fill: per-test transaction / script] |
| Secrets | Dummy values only |

## 5. Evidence

- CI run link or log
- Coverage summary
- Security scan result
- Restore drill log (when applicable)

## 6. Done criteria

- [ ] Tests added for the change
- [ ] All suites pass
- [ ] Coverage meets target
- [ ] Evidence recorded in the phase file
- [ ] Test plan updated when scope changes
