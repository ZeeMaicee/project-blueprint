# 15 — Workflow

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

Before Stage 4 sign-off, before coding, and before Gate 2, run the full validator and digest without `--stage` plus the manual consistency review. Repeat after relevant changes. Resolve all errors and open CRITICAL/HIGH findings.

After Stage 4 approval, prepare the PRE checklist and §2.5 evidence for the active phase. Run `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare`. On `PREPARED`, obtain the user's G1-14 confirmation, record PRE sign-off, §2.5 and §2.6, then record Gate 1 as Passed with dated G1-12 report evidence. Require `READY` from `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` before coding.

Hard rules, mandatory security controls, required approvals and applicable gate checks cannot be waived. Only residual risks outside those requirements may be accepted by the user in writing with an owner and expiry.

| Field | Value |
|---|---|
| Project | Link Checker |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Approved |
| Created | 2026-12-10 |
| Used by | Orchestrator, all agents |

## 1. End-to-end flow

```mermaid
flowchart TD
    A[Discovery] --> B[Scaffold]
    B --> C1[Stage 1: business scope docs]
    C1 --> U1[Stage 1 clarify + sign-off]
    U1 --> C2[Stage 2: requirements + architecture docs]
    C2 --> U2[Stage 2 clarify + sign-off]
    U2 --> C3[Stage 3: quality + delivery docs]
    C3 --> U3[Stage 3 clarify + sign-off]
    U3 --> E[Stage 4: phase plan + agent pack]
    E --> C4[Full consistency check]
    C4 --> U4[Stage 4 sign-off]
    U4 --> Prep[Full consistency and prepare PRE]
    Prep --> User[Confirm G1-14 and record Gate 1]
    User --> U5[Final preflight READY]
    U5 --> G[Phase loop]
    G --> H[Full consistency and Gate 2 - pre-deploy]
    H --> I[Deploy]
    I --> J[Gate 3 - post-deploy]
    J --> K[Operations + memory]
```

## 2. Phase loop

```mermaid
flowchart LR
    A[Orchestrator picks phase] --> A2[Read memory + preflight]
    A2 --> B[Planner confirms tasks]
    B --> C{Design change?}
    C -- Yes --> D[Architect updates design]
    C -- No --> E[Backend / Frontend implement tests first]
    D --> Recheck[Re-confirm changed design and rerun checks]
    Recheck --> E
    E --> F[QA tests]
    F --> G[Security review]
    G --> G2[Converge check]
    G2 --> H[Reporter summary + memory handoff]
    H --> I{Acceptance + security pass and Converged?}
    I -- Yes --> J[Update tracker + memory]
    I -- No --> K[Fix or append CT tasks]
    K --> E
```

## 3. Gates

| Gate | When | Owner | Evidence |
|---|---|---|---|
| Gate 1 — Design | Before coding | Architect + Security + User | `docs/00-index.md` (incl. §2 sign-off), consistency report, `docs/checklists/requirements.md`, `docs/checklists/pre-execution.md` (`G1-14`), web launch requirements (`G1-15`) |
| Gate 2 — Pre-deploy | Before deploy | Security + DevOps + User | `docs/12-deployment-plan.md`, per-phase `Converged` verdicts, memory audit (`VR-12`), `docs/checklists/web-launch.md` (`WR-01`) for web UIs |
| Gate 3 — Post-deploy | Before done | DevOps + Security | Runbook + DRP, live web re-check (`PD-09`) |

## 4. User verification gate

The user verifies documents in **four ordered stages** recorded in `docs/00-index.md` §2.1–§2.3. Fill and present one stage at a time; never present all 14 documents at once, and do not fill a later stage's documents until the previous stage is Approved.

| Stage | Documents the user verifies | Unlocks |
|---|---|---|
| Stage 1 — Business scope | `00-index.md` (project brief + scope contract §1.1), `01-brd.md`, `02-prd.md` | Filling derived documents (Stage 2) |
| Stage 2 — Requirements & architecture | `03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (if UI) | Filling delivery documents (Stage 3) |
| Stage 3 — Quality & delivery | `10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Creating the phase plan and execution pack (Stage 4) |
| Stage 4 — Execution pack | `00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, `AGENTS.md`, the phase plan (`docs/phases/phase-*.md`), and the reviewer checklist `docs/checklists/requirements.md` | Coding (Phase 4), after execution readiness |

Before each stage sign-off, run clarify and the scoped deterministic checks (`bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"` and `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"`): no unresolved placeholder or error may remain in the stage's documents, and critical `[NEEDS CLARIFICATION]` markers must be resolved or waived. Deterministic scans cover blueprint-managed Markdown only (`docs/` plus scaffold-marked root `README.md`/`AGENTS.md`); use `.blueprintignore` or `--exclude` for legacy Markdown under `docs/`, and `--include` to scan an extra file.

Before Stage 4 approval, run the full consistency check (`validate-docs.sh` and `review-digest.sh` without `--stage`): no `ERROR` and zero open CRITICAL/HIGH findings. Record each stage and document decision in `docs/00-index.md` §2.3, waivers and resolved clarifications in §2.4, and initial every `[ASSUMPTION]` and key decision in §2.4 Decisions to confirm. If changes are requested, update that stage's documents, re-run clarify and the relevant checks, re-confirm, and update the sign-off rows.

Follow §2.2 of `docs/00-index.md`. Re-confirm changed documents in §2.3 before their related work. Check `05-hld.md` and `06-lld.md` before implementation, `09-uiux-spec.md` before UI work, `10-tdd.md` before technical coding, `11-test-plan.md` before QA, and `12-deployment-plan.md` and `13-operations-runbook.md` before Gate 2. Confirm `docs/checklists/web-launch.md` at Gate 2 for web UIs. Skip only valid `N/A` rows.

Do not start Phase 4 until all four stages are Approved in §2.3, every `[ASSUMPTION]`/key decision in §2.4 is initialed, the §2.6 verification coverage map has no unexplained `Pending` rows, the consistency check is clean, `docs/checklists/pre-execution.md` is complete and confirmed (§2.5, `G1-14`), and Gate 1 passes.

## 5. Stop conditions

Stop and ask the user when:

- Staged user verification sign-off is missing, a stage is `Pending`/`Changes requested`, or a requested change is unresolved
- The pre-execution checklist is incomplete or `G1-14` is not confirmed
- A request falls outside the scope contract (`docs/00-index.md` §1.1)
- Requirements are ambiguous or a critical `[NEEDS CLARIFICATION]` marker is unresolved
- A gate fails
- A destructive action or production access is needed
- Scope or cost grows beyond the plan
- A third-party tool/skill must be installed
- Two agents conflict on the same files
- The converge check reports open CRITICAL/HIGH/MEDIUM gaps that cannot be fixed within the phase

## 6. Per-phase checklist

- [ ] First phase only: all four stages Approved (`docs/00-index.md` §2.3), §2.4 Decisions to confirm initialed, §2.6 coverage map has no unexplained `Pending` rows, and Gate 1 passed
- [ ] Pre-execution checklist complete and `G1-14` confirmed
- [ ] Previous phase Done
- [ ] Memory read; last handoff and open questions reviewed
- [ ] Phase file and acceptance criteria read
- [ ] Tasks follow the traceable format (`T-001 [P] [FR-xx] [path] ...`); tests first
- [ ] Tasks are implementation-sized per the code-efficiency rules; any size trigger is justified in the evidence
- [ ] Tasks assigned with handoff format
- [ ] Implementation complete
- [ ] Tests pass
- [ ] Code-efficiency check passed (reuse first, no dead or duplicated code or speculative abstraction; net diff size recorded)
- [ ] Security checks pass
- [ ] For web UIs: touched pages pass web launch checks (`docs/checklists/web-launch.md`) with evidence, or `N/A — no web UI` is recorded
- [ ] Converge check verdict is `Converged` (all mandatory gaps fixed)
- [ ] Evidence recorded
- [ ] Memory updated with a current session handoff (`SH-xx`)
- [ ] Tracker and memory updated
- [ ] User informed

<!-- project-blueprint: v1.14.0 -->
