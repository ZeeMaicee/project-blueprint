# Consistency Check — Read-Only Cross-Document Analysis

Run scoped checks before each stage sign-off. Before Stage 4 sign-off, before coding, and before Gate 2, run the full validator and digest without `--stage` plus the manual consistency review. Repeat after relevant changes. Resolve all errors and open CRITICAL/HIGH findings.

**Strictly read-only.** Do not modify any file. Output a report; apply fixes only after the user approves. Never tick reviewer checkboxes.

## Automated checks

Set `SKILL_DIR` to the absolute directory containing the loaded Project Blueprint `SKILL.md` and `PROJECT_DIR` to the project root containing `docs/00-index.md`. Resolve `scripts/` and `references/` under the skill, and `docs/` under the project. The scaffold prints both paths. Set `STAGE` to 1–4 and `PHASE` to the actual filename, for example `phase-01-setup.md`.

```sh
# Per stage (Stage 1-4) during filling
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"

# Full project before Stage 4 sign-off, before coding, and before Gate 2
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR"
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR"
```

`validate-docs.sh` deterministically checks: required files, unresolved placeholders and clarification markers, code fence balance, required Mermaid diagrams and as-is/design-source anchors, internal links, and `.env` ignoring. Any `ERROR` blocks the stage sign-off; reproduce the output in the report. `review-digest.sh` lists every `[ASSUMPTION]`, `[NEEDS CLARIFICATION]`, and unresolved placeholder across the scanned Markdown files; every assumption must appear with user initials in `docs/00-index.md` §2.4 Decisions to confirm.

Scan scope is blueprint-managed Markdown only (`docs/` plus root `README.md`/`AGENTS.md` while they carry the scaffold marker), so repo-owned Markdown such as `CHANGELOG.md` or `vendor/` is not flagged. Use `.blueprintignore` or `--exclude <glob>` to skip legacy Markdown under `docs/`, and `--include <path>` to scan an extra file deliberately.

The full review covers the active manifest and additional Markdown. Required files cannot be excluded. Check pending fields against their deadlines. PRE is due after Stage 4 approval and before coding. Web launch results are due at Gate 2 and live checks at Gate 3. Keep these fields `Not yet due` until evidence exists. Block overdue evidence. A clean scan alone never grants approval.

## Manual analysis passes

Load only what you need (progressive disclosure): `docs/00-index.md`, `docs/01-brd.md` → `docs/14-drp.md`, `docs/checklists/requirements.md`, `docs/agents/00-project-rules.md` (hard rules), `docs/phases/`.

| Pass | What to detect |
|---|---|
| A. Duplication | Near-duplicate requirements/stories/entities; repeated conflicting statements |
| B. Ambiguity | Vague adjectives without measurable criteria; unresolved `[Fill]`, `[NEEDS CLARIFICATION]`, `TODO`, `TBD`, `{{...}}`; `[ASSUMPTION]` markers missing from `00-index.md` §2.4 Decisions to confirm or still uninitialed |
| C. Underspecification | Requirements missing object or measurable outcome; stories without acceptance criteria; endpoints without auth/error spec; fields without type/constraint; backup steps without owner |
| D. Hard-rule alignment | 3-2-1-1-0 mapped in `04-sad.md` and `14-drp.md`; MFA in SRS/SAD; production vs backup access separation; service vs user accounts; `.env`/secret handling; DB 3NF/BCNF with exceptions documented; security requirements present in SRS, not only in the gate checklist; existing design, architecture docs, and code baselines recorded (`04-sad.md` §1.1, `09-uiux-spec.md` §9, `11-test-plan.md` §1.1) and reused instead of redesigned or rewritten |
| E. Coverage gaps | Every BR → FR → NFR → API endpoint → ERD entity → test case (`TC-xx`) → phase task (`T-xx`); requirements with zero tests or zero phase tasks; orphan tasks with no requirement |
| F. Inconsistency | Terminology drift (same concept named differently); conflicting stack choices; ID collisions or gaps; timeline/scope mismatch; links pointing to missing files; ordering contradictions (e.g. deploy before backup) |

## Report format

```markdown
## Specification Analysis Report — <date>

| ID | Category | Severity | Location | Summary | Recommendation |
|---|---|---|---|---|---|
| A1 | Duplication | HIGH | docs/02-prd.md §5, docs/03-srs.md §3 | ... | ... |

### Coverage summary

| Requirement | Covered by task? | Task IDs | Test case | Notes |
|---|---|---|---|---|

### Metrics

- Total BR / FR / NFR:
- Total tasks:
- Coverage % (requirements with ≥1 task):
- Ambiguity count:
- Duplication count:
- Critical issues count:

### Next actions

- ...
```

- Finding IDs: category letter + number (`A1`, `B2`, ...), stable across reruns.
- Limit: 50 findings; aggregate the rest as "overflow: N additional findings".
- Findings must cite concrete locations (file + section or line) — no generic advice.
- Rerunning without changes should produce the same IDs and counts.

## Severity

| Severity | Meaning |
|---|---|
| CRITICAL | Violates a hard rule (`references/security-baseline.md`); missing core document/section; unresolved `[NEEDS CLARIFICATION]` on a critical item; core requirement with zero coverage |
| HIGH | Duplicate or conflicting requirement; untestable acceptance criterion; ambiguous security/performance attribute; API endpoint without auth/error spec; requirement missing from traceability |
| MEDIUM | Terminology drift; missing non-functional coverage; missing edge case; broken internal link |
| LOW | Style/wording improvement; minor redundancy |

## Next actions and gate

- **CRITICAL/HIGH open** → do not request that stage's user sign-off yet. Fix (with user approval), then rerun until zero.
- **MEDIUM/LOW** → list suggestions; the user decides whether to fix now or accept.
- End the report with a short "Next actions" block naming the document to edit.
- Re-run after changes. A clean full report plus a clean full `validate-docs.sh` run is the Gate 1 evidence for `G1-12`.
- If the report finds nothing, output a success report with metrics (zero issues) — never invent findings.
