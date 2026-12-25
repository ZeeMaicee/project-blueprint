#!/usr/bin/env bash
#
# Smoke tests for Project Blueprint scripts and scaffold.
# Usage: bash tests/smoke.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/pb-smoke.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

pass() {
  echo "ok:   $*"
}

assert_file() {
  [[ -f "$1" ]] || fail "missing file: ${1#"$TMP"/}"
}

assert_contains() {
  grep -qF -- "$2" "$1" || fail "expected '$2' in ${1#"$TMP"/}"
}

assert_not_contains() {
  ! grep -qF -- "$2" "$1" || fail "unexpected '$2' in ${1#"$TMP"/}"
}

expect_exit() {
  local want="$1" rc=0
  shift
  "$@" >"$TMP/out.txt" 2>&1 || rc=$?
  if [[ "$rc" != "$want" ]]; then
    cat "$TMP/out.txt" >&2
    fail "expected exit $want, got $rc: $*"
  fi
}

# ---------------------------------------------------------------------------
echo "== CLI help =="
bash "$ROOT/scripts/scaffold.sh" --help >/dev/null
bash "$ROOT/scripts/validate-docs.sh" --help >/dev/null
bash "$ROOT/scripts/review-digest.sh" --help >/dev/null
bash "$ROOT/scripts/preflight.sh" --help >/dev/null
bash "$ROOT/scripts/doctor.sh" --help >/dev/null
pass "help flags exit 0"

# ---------------------------------------------------------------------------
echo "== Slash command packaging =="
CMD_FILE="$ROOT/commands/project-blueprint.md"
assert_file "$CMD_FILE"
[[ "$(head -n 1 "$CMD_FILE")" == "---" ]] || fail "slash command needs YAML frontmatter"
grep -q '^description: ' "$CMD_FILE" || fail "slash command needs a description"
assert_contains "$CMD_FILE" 'project-blueprint'
assert_contains "$CMD_FILE" "\$ARGUMENTS"
if grep -q '^template:' "$CMD_FILE" || grep -q '!`' "$CMD_FILE"; then
  fail "slash command must not set template or run shell blocks"
fi
TILDE='~'
for doc in README.md README.id.md; do
  assert_contains "$ROOT/$doc" 'commands/project-blueprint.md'
  assert_contains "$ROOT/$doc" '/project-blueprint'
  assert_contains "$ROOT/$doc" "${TILDE}/.config/opencode/commands/"
  assert_contains "$ROOT/$doc" "${TILDE}/.claude/commands/"
done
pass "/project-blueprint command file and install instructions are present"

# ---------------------------------------------------------------------------
echo "== Usability docs =="
for doc in QUICKSTART.md QUICKSTART.id.md references/glossary.md scripts/doctor.sh; do
  assert_file "$ROOT/$doc"
done
assert_contains "$ROOT/QUICKSTART.md" "[Bahasa Indonesia](QUICKSTART.id.md)"
assert_contains "$ROOT/QUICKSTART.id.md" "[English](QUICKSTART.md)"
for doc in QUICKSTART.md QUICKSTART.id.md; do
  assert_contains "$ROOT/$doc" 'scripts/doctor.sh'
  assert_contains "$ROOT/$doc" 'references/glossary.md'
done
for doc in README.md README.id.md; do
  assert_contains "$ROOT/$doc" 'QUICKSTART'
  assert_contains "$ROOT/$doc" 'references/glossary.md'
  assert_contains "$ROOT/$doc" 'scripts/doctor.sh'
  assert_contains "$ROOT/$doc" '### Command cheat sheet'
  assert_contains "$ROOT/$doc" '## Troubleshooting'
done
assert_contains "$ROOT/README.md" '## Choose your path'
assert_contains "$ROOT/README.id.md" '## Pilih jalurmu'
assert_contains "$ROOT/references/glossary.md" 'G1-14'
assert_contains "$ROOT/references/glossary.md" 'PRE-xxx'
assert_contains "$ROOT/SKILL.md" '## Start here'
assert_contains "$ROOT/SKILL.md" 'references/glossary.md'
assert_contains "$ROOT/SKILL.md" 'scripts/doctor.sh'
assert_contains "$ROOT/SKILL.md" 'Efficient code, not bloated code'
assert_contains "$ROOT/README.md" '**Efficient code**'
assert_contains "$ROOT/README.id.md" '**Efficient code**'
assert_contains "$ROOT/references/converge.md" 'code economy'
assert_contains "$ROOT/references/glossary.md" 'Size trigger'
assert_contains "$CMD_FILE" 'docs/00-index.md'
assert_contains "$CMD_FILE" 'Round 0'
assert_contains "$ROOT/site/index.html" 'How do I check that the skill is installed correctly?'
assert_contains "$ROOT/site/id/index.html" 'Bagaimana cara memastikan skill sudah terpasang dengan benar?'
assert_contains "$ROOT/site/index.html" 'QUICKSTART.md'
assert_contains "$ROOT/site/id/index.html" 'QUICKSTART.id.md'
assert_contains "$ROOT/site/llms.txt" 'QUICKSTART.md'
assert_contains "$ROOT/site/llms.txt" 'references/glossary.md'
pass "quick start, glossary, doctor, routing, and site FAQ are documented"

# ---------------------------------------------------------------------------
echo "== Question bank: portable contract =="
if ! perl "$ROOT/tests/check-question-bank.pl" "$ROOT/references/discovery.md" >"$TMP/question-bank.txt" 2>&1; then
  cat "$TMP/question-bank.txt" >&2
  fail "discovery question bank violates the portable question contract"
fi
pass "discovery question bank fits the portable limits (<=3 per round, header <=12, 2-3 / 2-4 multi-select options)"

grep -q "default for the rest" "$ROOT/references/discovery.md" || fail "discovery should document the per-round/remaining-round default fast path"
grep -q "default untuk sisanya" "$ROOT/references/discovery.md" || fail "discovery should include the Indonesian default fast-path phrases"
grep -q "default for the rest" "$ROOT/references/question-tools.md" || fail "question-tools should document the per-round/remaining-round default fast path"
grep -q "default untuk sisanya" "$ROOT/references/question-tools.md" || fail "question-tools should include the Indonesian default fast-path phrases"
grep -q "default untuk sisanya" "$ROOT/SKILL.md" || fail "SKILL.md should include the Indonesian default fast-path hint"
pass "fast path supports per-round and remaining-round defaults in English and Indonesian (no extra options)"

grep -q "Round 1C — Existing design, documents, and code" "$ROOT/references/discovery.md" || fail "discovery should include Round 1C for existing assets"
grep -q "Q1.6 — Existing design assets" "$ROOT/references/discovery.md" || fail "discovery should ask about existing design assets"
grep -q "Q1.7 — Existing documents and architecture" "$ROOT/references/discovery.md" || fail "discovery should ask about existing documents and architecture"
grep -q "Q1.8 — Existing code or repository" "$ROOT/references/discovery.md" || fail "discovery should ask about existing code or a repository"
pass "discovery Round 1C covers existing design, documents, and code"

grep -q "Round 0 — Project mode and output language" "$ROOT/references/discovery.md" || fail "discovery should include Round 0 for the project mode and output language"
grep -q "Q0.1 — Project documentation mode" "$ROOT/references/discovery.md" || fail "discovery should ask for the project mode"
grep -q "Q0.2 — Output language" "$ROOT/references/discovery.md" || fail "discovery should ask for the output language"
grep -q "^  - \`Bahasa Indonesia\` —" "$ROOT/references/discovery.md" || fail "Q0.2 should offer Bahasa Indonesia"
grep -q "^  - \`English\` —" "$ROOT/references/discovery.md" || fail "Q0.2 should offer English"
grep -q '^| Output language |' "$ROOT/references/document-templates/00-index.md" || fail "00-index should record Output language"
pass "discovery Round 0 asks for the project mode and output language (Bahasa Indonesia or English)"

# ---------------------------------------------------------------------------
echo "== Landing site: SEO and static assets =="
if ! perl "$ROOT/tests/check-site.pl" "$ROOT/site" >"$TMP/site.txt" 2>&1; then
  cat "$TMP/site.txt" >&2
  fail "landing site violates the SEO/static asset checks"
fi
pass "landing site passes canonical, social, JSON-LD, sitemap, robots, and llms.txt checks"

BADTMP="$TMP/bad-site"
mkdir -p "$BADTMP"
cp -R "$ROOT/site/." "$BADTMP/"
perl -0pi -e 's{<link rel="canonical" href="[^"]+">}{}' "$BADTMP/index.html"
if perl "$ROOT/tests/check-site.pl" "$BADTMP" >"$TMP/site-bad.txt" 2>&1; then
  fail "site checker should reject a page without a canonical URL"
fi
grep -q "canonical URL mismatch" "$TMP/site-bad.txt" || fail "site checker should report missing canonical URL"
pass "site checker rejects pages with missing canonical URLs"

BADBANK="$TMP/bad-bank.md"
cat >"$BADBANK" <<'EOF'
## Round 1A — Too many
### Q1.1 — Bad header
- header: `This header is too long`
- question: `Missing question mark`
- options:
  - `One` — First.
  - `Two` — Second.
  - `Three` — Third.
  - `Four` — Fourth.
### Q1.2 — Missing description
- header: `Second`
- question: `Valid?`
- options:
  - `One` — First.
  - `Two`
### Q1.3 — Third
- header: `Third`
- question: `Valid?`
- options:
  - `One (Recommended)` — First.
  - `Two` — Second.
  - `PCI-DSS` — Payment card data handling.
### Q1.4 — Fourth
- header: `Fourth`
- question: `Valid?`
- options:
  - `One` — First.
  - `Two` — Second.
EOF

if perl "$ROOT/tests/check-question-bank.pl" "$BADBANK" >"$TMP/question-bank-bad.txt" 2>&1; then
  fail "question bank checker should reject an invalid bank"
fi
grep -q "max 12" "$TMP/question-bank-bad.txt" || fail "checker should report oversized header"
grep -q "must end with '?'" "$TMP/question-bank-bad.txt" || fail "checker should report missing question mark"
grep -q "options (max 3)" "$TMP/question-bank-bad.txt" || fail "checker should report too many single-select options"
grep -q "option must use" "$TMP/question-bank-bad.txt" || fail "checker should report malformed option line"
grep -q "must be 1-3 per call" "$TMP/question-bank-bad.txt" || fail "checker should report too many questions per round"
grep -q "bare acronym" "$TMP/question-bank-bad.txt" || fail "checker should report bare acronym option labels"
pass "question bank checker rejects oversized headers, options, bare acronyms, and rounds"

# ---------------------------------------------------------------------------
echo "== Scaffold: basic render =="
PROJECT="$TMP/demo-app"
bash "$ROOT/scripts/scaffold.sh" "$PROJECT" "Demo App" >/dev/null

assert_file "$PROJECT/README.md"
assert_file "$PROJECT/AGENTS.md"
assert_file "$PROJECT/.env.example"
assert_file "$PROJECT/.gitignore"
assert_file "$PROJECT/docs/checklists/requirements.md"
assert_file "$PROJECT/docs/checklists/pre-execution.md"
assert_file "$PROJECT/docs/checklists/web-launch.md"
assert_file "$PROJECT/docs/phases/.gitkeep"
assert_file "$PROJECT/docs/design/.gitkeep"

doc_count="$(find "$PROJECT/docs" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')"
[[ "$doc_count" == "15" ]] || fail "expected 15 project documents, got $doc_count"

agent_count="$(find "$PROJECT/docs/agents" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')"
[[ "$agent_count" == "22" ]] || fail "expected 22 agent documents, got $agent_count"

assert_contains "$PROJECT/README.md" "# Demo App"
assert_contains "$PROJECT/AGENTS.md" "Scope boundaries"
assert_contains "$PROJECT/AGENTS.md" "Before you write code"
assert_contains "$PROJECT/AGENTS.md" "four ordered stages"
assert_contains "$PROJECT/AGENTS.md" "<!-- project-blueprint:scaffold -->"
assert_contains "$PROJECT/README.md" "four ordered stages"
assert_contains "$PROJECT/README.md" "## Start here"
assert_contains "$PROJECT/README.md" "<!-- project-blueprint:scaffold -->"
assert_contains "$PROJECT/AGENTS.md" "## Session start"
assert_contains "$PROJECT/AGENTS.md" "## Code efficiency"
assert_contains "$PROJECT/AGENTS.md" "smallest readable code"
assert_contains "$PROJECT/AGENTS.md" "standard library"
assert_contains "$PROJECT/AGENTS.md" "Size trigger"
assert_contains "$PROJECT/docs/agents/00-project-rules.md" "smallest readable code"
assert_contains "$PROJECT/docs/agents/00-project-rules.md" "Size trigger"
assert_contains "$PROJECT/docs/agents/17-coding-standard.md" "### 3.1 Efficient code"
assert_contains "$PROJECT/docs/agents/17-coding-standard.md" "Size trigger"
assert_contains "$PROJECT/docs/agents/17-coding-standard.md" "Concise is not cryptic"
assert_contains "$PROJECT/docs/agents/06-backend-agent.md" "smallest readable implementation"
assert_contains "$PROJECT/docs/agents/07-frontend-agent.md" "smallest readable implementation"
assert_contains "$PROJECT/docs/agents/08-qa-agent.md" "code economy"
assert_contains "$PROJECT/docs/agents/03-orchestrator.md" "code-efficiency rules"
assert_contains "$PROJECT/docs/agents/15-workflow.md" "Code-efficiency check"
assert_contains "$PROJECT/docs/agents/12-reporter-agent.md" "net diff size"
assert_contains "$PROJECT/README.md" "Code efficiency"
assert_contains "$PROJECT/docs/00-index.md" "Scope boundaries"
assert_contains "$PROJECT/docs/00-index.md" "Output language"
assert_contains "$PROJECT/docs/00-index.md" "Execution readiness"
assert_contains "$PROJECT/docs/00-index.md" "Stage approvals"
assert_contains "$PROJECT/docs/00-index.md" "Document sign-off"
assert_contains "$PROJECT/docs/00-index.md" "Stage 1 — Business scope"
assert_contains "$PROJECT/docs/00-index.md" "Design source"
assert_contains "$PROJECT/docs/00-index.md" "Existing docs & code"
assert_contains "$PROJECT/docs/04-sad.md" "Current state (as-is baseline)"
assert_contains "$PROJECT/docs/09-uiux-spec.md" "Design sources and wireframes"
assert_contains "$PROJECT/docs/11-test-plan.md" "Existing test baseline"
assert_contains "$PROJECT/docs/agents/14-project-memory.md" "Session handoff log"
assert_contains "$PROJECT/docs/checklists/pre-execution.md" "G1-14"
assert_contains "$PROJECT/docs/checklists/web-launch.md" "WR-01"
assert_contains "$PROJECT/docs/checklists/web-launch.md" "WL-20"
assert_contains "$PROJECT/docs/09-uiux-spec.md" "Page inventory, goals and CTAs"
assert_contains "$PROJECT/docs/09-uiux-spec.md" "SEO, share metadata and branding"
assert_contains "$PROJECT/docs/12-deployment-plan.md" "Web launch record"
assert_not_contains "$PROJECT/README.md" "{{PROJECT_NAME}}"
assert_not_contains "$PROJECT/docs/00-index.md" "{{DATE}}"

if grep -rqF '{{' "$PROJECT" --include='*.md'; then
  fail "unsubstituted {{...}} placeholder left after scaffold"
fi
pass "scaffold renders 15 docs + 22 agent docs + 3 checklists + design folder"

# ---------------------------------------------------------------------------
echo "== Scaffold: skip existing and FORCE=1 =="
mkdir -p "$PROJECT/docs/design" "$PROJECT/src"
printf 'existing mockup reference\n' >"$PROJECT/docs/design/home.txt"
printf 'console.log("existing app");\n' >"$PROJECT/src/app.js"
echo "custom local edit" >>"$PROJECT/README.md"
bash "$ROOT/scripts/scaffold.sh" "$PROJECT" "Demo App" >/dev/null
assert_contains "$PROJECT/README.md" "custom local edit"
assert_contains "$PROJECT/docs/design/home.txt" "existing mockup reference"
assert_contains "$PROJECT/src/app.js" 'console.log("existing app");'
pass "existing files, design references, and code are preserved by default (brownfield-safe)"

FORCE=1 bash "$ROOT/scripts/scaffold.sh" "$PROJECT" "Demo App" >/dev/null
assert_not_contains "$PROJECT/README.md" "custom local edit"
assert_contains "$PROJECT/README.md" "# Demo App"
pass "FORCE=1 overwrites files"

# ---------------------------------------------------------------------------
echo "== Scaffold: default project name =="
PROJECT2="$TMP/my-cool-app"
bash "$ROOT/scripts/scaffold.sh" "$PROJECT2" >/dev/null
assert_contains "$PROJECT2/docs/00-index.md" "# my-cool-app — Project Index"
pass "default project name comes from the target directory"

# ---------------------------------------------------------------------------
echo "== Validate: fresh scaffold fails on placeholders =="
if bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" >"$TMP/validate-fresh.txt" 2>&1; then
  fail "validate-docs should fail on a fresh scaffold"
fi
grep -q "unresolved placeholder" "$TMP/validate-fresh.txt" || fail "expected placeholder error on fresh scaffold"
pass "fresh scaffold is rejected"

# ---------------------------------------------------------------------------
echo "== Validate: staged sign-off checks =="
STAGED="$TMP/staged-app"
bash "$ROOT/scripts/scaffold.sh" "$STAGED" "Staged App" >/dev/null
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$STAGED" --stage 1 --quiet
for stage1_doc in 00-index.md 01-brd.md 02-prd.md; do
  perl -pi -e 's/\{\{PROJECT_NAME\}\}/Staged App/g; s/\{\{DATE\}\}/2026-12-17/g; s/\| Output language \| \[Fill: Bahasa Indonesia \/ English\] \|/| Output language | English |/g; s/\[Fill(?::[^\]]*)?\]/filled/g; s/\bTODO\b/done/g; s/\bTBD\b/determined/g;' "$STAGED/docs/$stage1_doc"
done
bash "$ROOT/scripts/validate-docs.sh" "$STAGED" --stage 1 >"$TMP/staged-validate-1.txt" 2>&1 || {
  cat "$TMP/staged-validate-1.txt" >&2
  fail "validate-docs --stage 1 should pass once Stage 1 documents are filled"
}
grep -q "stage scan: cumulative through Stage 1" "$TMP/staged-validate-1.txt" || fail "validator should report the stage scan scope"
bash "$ROOT/scripts/review-digest.sh" "$STAGED" --stage 1 >"$TMP/staged-digest-1.txt" 2>&1 || fail "review-digest --stage 1 should succeed"
grep -qF "Summary: 0 assumption(s), 0 open clarification(s), 0 unresolved placeholder(s), 0 malformed marker(s) in blueprint scope." "$TMP/staged-digest-1.txt" || {
  cat "$TMP/staged-digest-1.txt" >&2
  fail "Stage 1 digest should be clean while later stages are still placeholders"
}
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$STAGED" --stage 2 --quiet
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$STAGED" --quiet
bash "$ROOT/scripts/review-digest.sh" "$STAGED" --stage 2 >"$TMP/staged-digest-2.txt" 2>&1 || fail "review-digest --stage 2 should succeed"
grep -q "docs/03-srs.md:" "$TMP/staged-digest-2.txt" || fail "Stage 2 digest should include Stage 2 placeholders"
grep -q "docs/14-drp.md:" "$TMP/staged-digest-2.txt" && fail "Stage 2 digest should not include Stage 3 documents"
pass "stage 1 passes while later stages stay untouched; stage 2+ placeholders are deferred"

# ---------------------------------------------------------------------------
echo "== Validate: filled project passes =="
fill_placeholders() {
  find "$1" -type d -name .git -prune -o -type f -name '*.md' -exec \
    perl -pi -e 's/\{\{PROJECT_NAME\}\}/Demo App/g; s/\{\{DATE\}\}/2026-12-17/g; s/\| Output language \| \[Fill: Bahasa Indonesia \/ English\] \|/| Output language | English |/g; s/\[Fill(?::[^\]]*)?\]/filled/g; s/\bTODO\b/done/g; s/\bTBD\b/determined/g;' {} +
}

make_phase() {
  cat >"$1/docs/phases/phase-01-setup.md" <<'EOF'
# Phase 01 — Setup

| Field | Value |
|---|---|
| Status | In progress |
| Depends on | — |
| Goal | Repository skeleton |

## Scope

- In scope: repository setup
- Out of scope: features

## Tasks

- [ ] T-001 [FR-01] [`README.md`] Create the repository README

## Acceptance criteria

- [ ] AC-01 README exists

## Security checks

- [ ] SC-01 No secrets in the repository

## Verification evidence

| Check | Command / evidence | Result |
|---|---|---|
| AC-01 | `test -f README.md` | Planned |
| SC-01 | Scan for secrets | Planned |
EOF
}

make_phase "$PROJECT"
fill_placeholders "$PROJECT"
bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" >"$TMP/validate-clean.txt" 2>&1 || {
  cat "$TMP/validate-clean.txt" >&2
  fail "validate-docs should pass on a filled scaffold"
}
grep -q "Result: PASS" "$TMP/validate-clean.txt" || fail "expected PASS result"
pass "filled scaffold passes validate-docs"

# ---------------------------------------------------------------------------
echo "== Validate: index status tokens =="
cp "$PROJECT/docs/00-index.md" "$TMP/index-status.bak"
perl -0pi -e 's/(\| `docs\/checklists\/web-launch\.md` \|[^\n]*\| )Not yet due( \|)/${1}Agent-checked — local evidence${2}/' "$PROJECT/docs/00-index.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
grep -q "§2.6 coverage row 'docs/checklists/web-launch.md' has invalid status 'Agent-checked — local evidence'" "$TMP/out.txt" || fail "validator should reject a decorated §2.6 coverage status"
cp "$TMP/index-status.bak" "$PROJECT/docs/00-index.md"
perl -0pi -e 's/(\| 01 \| phases\/phase-01-[^|]*\| )Not started/$1Selesai/' "$PROJECT/docs/00-index.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
grep -q "§4 phase tracker row '01' has invalid status 'Selesai'" "$TMP/out.txt" || fail "validator should reject an invalid §4 phase status"
cp "$TMP/index-status.bak" "$PROJECT/docs/00-index.md"
perl -0pi -e 's/(\| Gate 1 — Design \| Coding starts \| )Not started/$1In review/' "$PROJECT/docs/00-index.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
grep -q "§5 security gate row 'Gate 1 — Design' has invalid status 'In review'" "$TMP/out.txt" || fail "validator should reject an invalid §5 gate status"
cp "$TMP/index-status.bak" "$PROJECT/docs/00-index.md"
bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet >/dev/null || fail "validator should pass again with canonical index statuses"
pass "validate-docs rejects non-canonical status tokens in §2.6, §4, and §5"

assert_contains "$PROJECT/docs/00-index.md" "| Project mode | Full blueprint |"

# ---------------------------------------------------------------------------
echo "== Doctor: install and project health =="
bash "$ROOT/scripts/doctor.sh" >"$TMP/doctor-skill.txt" 2>&1 || {
  cat "$TMP/doctor-skill.txt" >&2
  fail "doctor.sh should pass on the skill installation"
}
grep -qF "Result: OK" "$TMP/doctor-skill.txt" || fail "doctor.sh should report Result: OK"
bash "$ROOT/scripts/doctor.sh" "$PROJECT" >"$TMP/doctor-project.txt" 2>&1 || {
  cat "$TMP/doctor-project.txt" >&2
  fail "doctor.sh should pass on a filled project"
}
grep -qF "project mode: Full blueprint" "$TMP/doctor-project.txt" || fail "doctor should report the project mode"
grep -qF "output language: English" "$TMP/doctor-project.txt" || fail "doctor should report the output language"
grep -qF "validate-docs: PASS" "$TMP/doctor-project.txt" || fail "doctor should report validator success"
mkdir -p "$TMP/broken-skill/scripts"
cp "$ROOT/scripts/doctor.sh" "$TMP/broken-skill/scripts/"
if bash "$TMP/broken-skill/scripts/doctor.sh" >"$TMP/doctor-bad.txt" 2>&1; then
  fail "doctor.sh should fail when skill files are missing"
fi
grep -qF "Result: FAIL" "$TMP/doctor-bad.txt" || fail "doctor.sh should report Result: FAIL on a broken install"
expect_exit 2 bash "$ROOT/scripts/doctor.sh" --bogus-flag
expect_exit 2 bash "$ROOT/scripts/doctor.sh" "$TMP/does-not-exist"
pass "doctor.sh verifies the install, reports project health, and fails clearly"

# ---------------------------------------------------------------------------
echo "== Review digest: assumptions and open questions =="
DIGEST="$ROOT/scripts/review-digest.sh"
bash "$DIGEST" "$PROJECT" >"$TMP/digest-clean.txt" 2>&1 || fail "review-digest should succeed on a clean project"
grep -qF "Summary: 0 assumption(s), 0 open clarification(s), 0 unresolved placeholder(s), 0 malformed marker(s) in blueprint scope." "$TMP/digest-clean.txt" || {
  cat "$TMP/digest-clean.txt" >&2
  fail "clean project should have an empty review digest"
}
cp "$PROJECT/docs/03-srs.md" "$TMP/srs-digest.bak"
printf '\n[ASSUMPTION: default session timeout is 30 minutes]\n[NEEDS CLARIFICATION: who owns backup restore drills?]\n' >>"$PROJECT/docs/03-srs.md"
bash "$DIGEST" "$PROJECT" >"$TMP/digest-markers.txt" 2>&1 || fail "review-digest should succeed with markers"
grep -qF "Assumptions to confirm (1):" "$TMP/digest-markers.txt" || fail "digest should count 1 assumption"
grep -qE 'docs/03-srs\.md:[0-9]+: \[ASSUMPTION: default session timeout is 30 minutes\]' "$TMP/digest-markers.txt" || fail "digest should print assumption with file and line"
grep -qF "Open clarifications (1):" "$TMP/digest-markers.txt" || fail "digest should count 1 open clarification"
grep -qE 'docs/03-srs\.md:[0-9]+: \[NEEDS CLARIFICATION: who owns backup restore drills\?\]' "$TMP/digest-markers.txt" || fail "digest should print open clarification with file and line"
cp "$TMP/srs-digest.bak" "$PROJECT/docs/03-srs.md"
pass "review-digest lists assumptions, open clarifications, and placeholders"

cp "$PROJECT/docs/03-srs.md" "$TMP/srs-stage.bak"
cp "$PROJECT/docs/agents/20-roadmap.md" "$TMP/roadmap-stage.bak"
printf '\n[ASSUMPTION: stage-two-only]\n' >>"$PROJECT/docs/03-srs.md"
printf '\n[ASSUMPTION: stage-four-only]\n' >>"$PROJECT/docs/agents/20-roadmap.md"
bash "$DIGEST" "$PROJECT" --stage 1 >"$TMP/digest-stage-1.txt" 2>&1 || fail "review-digest --stage 1 should succeed"
grep -q "stage-two-only\|stage-four-only" "$TMP/digest-stage-1.txt" && fail "Stage 1 digest should exclude later stage markers"
bash "$DIGEST" "$PROJECT" --stage 2 >"$TMP/digest-stage-2.txt" 2>&1 || fail "review-digest --stage 2 should succeed"
grep -q "docs/03-srs.md:.*stage-two-only" "$TMP/digest-stage-2.txt" || fail "--stage 2 digest should include Stage 2 assumptions"
grep -q "stage-four-only" "$TMP/digest-stage-2.txt" && fail "--stage 2 digest should exclude Stage 4 agent-pack markers"
bash "$DIGEST" "$PROJECT" --stage 4 >"$TMP/digest-stage-4.txt" 2>&1 || fail "review-digest --stage 4 should succeed"
grep -q "docs/03-srs.md:.*stage-two-only" "$TMP/digest-stage-4.txt" || fail "--stage 4 digest should be cumulative"
grep -q "docs/agents/20-roadmap.md:.*stage-four-only" "$TMP/digest-stage-4.txt" || fail "--stage 4 digest should include agent-pack assumptions"
cp "$TMP/srs-stage.bak" "$PROJECT/docs/03-srs.md"
cp "$TMP/roadmap-stage.bak" "$PROJECT/docs/agents/20-roadmap.md"
pass "review-digest --stage scopes markers cumulatively through the requested stage"

# ---------------------------------------------------------------------------
echo "== Scan scope: brownfield Markdown, ignore, exclude, and include =="
BROWN="$TMP/brownfield-app"
cp -R "$PROJECT" "$BROWN"
cat >"$BROWN/CHANGELOG.md" <<'EOF'
# Old changelog
- TODO legacy entry [Fill: old] [NEEDS CLARIFICATION: old?]
[broken](missing.md)
EOF
mkdir -p "$BROWN/vendor/old" "$BROWN/notes"
printf 'TODO vendor [Fill] [broken](missing.md)\n' >"$BROWN/vendor/old/README.md"
printf 'TODO old mockup [Fill] [broken](missing.md)\n' >"$BROWN/docs/design/old-notes.md"
printf '# Legacy note\nTODO [Fill] [broken](missing.md)\n' >"$BROWN/notes/legacy.md"
cp "$BROWN/README.md" "$TMP/brown-readme.bak"
cp "$BROWN/AGENTS.md" "$TMP/brown-agents.bak"
printf '# Legacy repo README\n\nTODO [Fill] [broken](gone.md)\n' >"$BROWN/README.md"
printf '# Legacy repo AGENTS\n\nTODO [broken](gone.md)\n' >"$BROWN/AGENTS.md"

bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --quiet >"$TMP/brown-validate.txt" 2>&1 || {
  cat "$TMP/brown-validate.txt" >&2
  fail "repo-owned brownfield Markdown should not trigger validation errors"
}
bash "$DIGEST" "$BROWN" >"$TMP/brown-digest.txt" 2>&1 || fail "review-digest should succeed on a brownfield project"
grep -qF "Summary: 0 assumption(s), 0 open clarification(s), 0 unresolved placeholder(s), 0 malformed marker(s) in blueprint scope." "$TMP/brown-digest.txt" || {
  cat "$TMP/brown-digest.txt" >&2
  fail "repo-owned Markdown, vendor/, docs/design/, and unsentineled root files should be out of scan scope"
}
pass "legacy CHANGELOG, vendor, docs/design, extra root Markdown, and unsentineled README/AGENTS are not scanned"

bash "$DIGEST" "$BROWN" --stage 4 >"$TMP/brown-owned.txt"
assert_contains "$TMP/brown-owned.txt" "Effective scan: 39 file(s) in blueprint scope"
assert_not_contains "$TMP/brown-owned.txt" "  - README.md [manifest]"
assert_not_contains "$TMP/brown-owned.txt" "  - AGENTS.md [manifest]"
cp "$PROJECT/README.md" "$BROWN/README.md"
printf '\nTODO scaffold-marked README marker\n' >>"$BROWN/README.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --quiet
bash "$DIGEST" "$BROWN" >"$TMP/brown-sentinel-digest.txt" 2>&1 || fail "review-digest should succeed with a sentinel README"
grep -q "README.md:.*TODO" "$TMP/brown-sentinel-digest.txt" || fail "scaffold-marked README.md should be scanned"
cp "$TMP/brown-readme.bak" "$BROWN/README.md"
cp "$TMP/brown-agents.bak" "$BROWN/AGENTS.md"
pass "root README.md is scanned only while it carries the scaffold marker"

printf '# Legacy docs note\nTODO [Fill] [broken](missing.md)\n' >"$BROWN/docs/legacy-notes.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --quiet
printf 'docs/legacy-*.md\n' >"$BROWN/.blueprintignore"
bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --quiet >/dev/null || fail ".blueprintignore should exclude legacy Markdown under docs/"
bash "$DIGEST" "$BROWN" >"$TMP/brown-ignore-digest.txt" 2>&1 || fail "review-digest should honor .blueprintignore"
grep -qF "Summary: 0 assumption(s), 0 open clarification(s), 0 unresolved placeholder(s), 0 malformed marker(s) in blueprint scope." "$TMP/brown-ignore-digest.txt" || fail ".blueprintignore should remove legacy docs from the digest"
bash "$DIGEST" "$BROWN" --include docs/legacy-notes.md >"$TMP/brown-ignore-include.txt" 2>&1 || fail "review-digest should succeed when include is excluded"
grep -q "docs/legacy-notes.md:" "$TMP/brown-ignore-include.txt" && fail "excludes should still win over explicit includes"
cp "$BROWN/.blueprintignore" "$TMP/brown-ignore.bak"
rm "$BROWN/.blueprintignore"
bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --exclude 'docs/legacy-*.md' --quiet >/dev/null || fail "--exclude should skip legacy Markdown under docs/"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --quiet
cp "$TMP/brown-ignore.bak" "$BROWN/.blueprintignore"
pass ".blueprintignore and --exclude skip legacy Markdown under docs/ (and win over includes)"

bash "$DIGEST" "$BROWN" --include notes/legacy.md >"$TMP/brown-include-digest.txt" 2>&1 || fail "review-digest --include should succeed"
grep -qE 'notes/legacy\.md:[0-9]+: (TODO|\[Fill)' "$TMP/brown-include-digest.txt" || fail "--include should add an extra file to the digest"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --include notes/legacy.md --quiet
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$BROWN" --include docs/design --quiet
pass "--include scans extra files or directories deliberately, even outside the default scope"

bash "$DIGEST" "$BROWN" --stage 4 >"$TMP/brown-stage4-digest.txt" 2>&1 || fail "review-digest --stage 4 should succeed on a brownfield project"
grep -qF "Effective scan: 41 file(s) in blueprint scope" "$TMP/brown-stage4-digest.txt" || fail "Stage 4 digest should report its scanned count"
pass "staged scope works on a brownfield project without dragging in repo-owned files"

# ---------------------------------------------------------------------------
echo "== Scaffold: lean mode =="
LEAN="$TMP/lean-app"
bash "$ROOT/scripts/scaffold.sh" "$LEAN" "Lean App" --mode lean >/dev/null

assert_file "$LEAN/README.md"
assert_file "$LEAN/docs/00-index.md"
assert_file "$LEAN/docs/01-brd.md"
assert_file "$LEAN/docs/04-sad.md"
assert_file "$LEAN/docs/07-ddd.md"
assert_file "$LEAN/docs/14-drp.md"
assert_file "$LEAN/docs/checklists/pre-execution.md"
assert_file "$LEAN/docs/agents/README.md"
assert_file "$LEAN/docs/agents/03-orchestrator.md"
assert_file "$LEAN/docs/agents/20-roadmap.md"
for skipped in 05-hld.md 06-lld.md 10-tdd.md; do
  [[ ! -e "$LEAN/docs/$skipped" ]] || fail "lean mode should not generate docs/$skipped"
done
for skipped_agent in 01-system-overview.md 05-architect-agent.md 16-repository-structure.md; do
  [[ ! -e "$LEAN/docs/agents/$skipped_agent" ]] || fail "lean mode should not generate docs/agents/$skipped_agent"
done
assert_contains "$LEAN/docs/00-index.md" "| Project mode | Lean mode |"
assert_contains "$LEAN/docs/00-index.md" "| security-audit | No — lean mode |"
assert_contains "$LEAN/docs/00-index.md" "| ui-ux-pro-max | No — lean mode |"
assert_contains "$LEAN/docs/00-index.md" "| 05-hld.md | N/A |"
assert_file "$LEAN/docs/13-operations-runbook.md"
assert_contains "$LEAN/docs/00-index.md" "| 13-operations-runbook.md | Draft |"
assert_contains "$LEAN/AGENTS.md" "## Code efficiency"
assert_contains "$LEAN/AGENTS.md" "Size trigger"
assert_contains "$LEAN/docs/agents/00-project-rules.md" "smallest readable code"
assert_contains "$LEAN/docs/agents/03-orchestrator.md" "code-efficiency rules"
assert_contains "$LEAN/docs/agents/15-workflow.md" "Code-efficiency check"
assert_contains "$LEAN/docs/agents/12-reporter-agent.md" "net diff size"
assert_contains "$LEAN/docs/00-index.md" "2.6 Verification coverage map"
assert_contains "$LEAN/docs/00-index.md" "| \`docs/05-hld.md\` | User | Stage 2 approval | N/A — lean mode |"
assert_contains "$LEAN/docs/00-index.md" "| \`docs/agents/01-system-overview.md\` | Agent + Validator | Stage 4 approval | N/A — lean mode |"
assert_contains "$LEAN/docs/00-index.md" "| \`docs/agents/00-project-rules.md\` | User + Validator | Stage 4 approval | Pending |"
assert_contains "$LEAN/docs/agents/README.md" "Lean mode"
assert_not_contains "$LEAN/docs/agents/README.md" "01-system-overview.md"
pass "scaffold --mode lean generates the core set and marks skipped documents N/A"

if bash "$ROOT/scripts/scaffold.sh" "$TMP/bad-mode" "Bad" --mode bogus >"$TMP/bad-mode.txt" 2>&1; then
  fail "scaffold should reject an unknown mode"
fi
pass "scaffold rejects unknown modes"

make_phase "$LEAN"
fill_placeholders "$LEAN"
bash "$ROOT/scripts/validate-docs.sh" "$LEAN" >"$TMP/validate-lean.txt" 2>&1 || {
  cat "$TMP/validate-lean.txt" >&2
  fail "validate-docs should pass on a filled lean scaffold"
}
grep -q "project mode: lean" "$TMP/validate-lean.txt" || fail "expected lean mode detection"
grep -q "Result: PASS" "$TMP/validate-lean.txt" || fail "expected PASS result for lean mode"
pass "filled lean scaffold passes validate-docs in lean mode"

cp "$LEAN/docs/02-prd.md" "$TMP/lean-prd.bak"
rm "$LEAN/docs/02-prd.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$LEAN" --quiet
cp "$TMP/lean-prd.bak" "$LEAN/docs/02-prd.md"
pass "lean mode still requires core documents"

# ---------------------------------------------------------------------------
echo "== Validate: error detection =="
SRS="$PROJECT/docs/03-srs.md"
cp "$SRS" "$TMP/srs.bak"

echo '- [ ] [Fill: leftover placeholder]' >>"$SRS"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/srs.bak" "$SRS"
pass "leftover [Fill:] placeholder is caught"

echo '```sh' >>"$SRS"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/srs.bak" "$SRS"
pass "unbalanced code fence is caught"

echo '[broken link](missing-doc.md)' >>"$SRS"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/srs.bak" "$SRS"
pass "broken relative Markdown link is caught"

echo '[NEEDS CLARIFICATION: who owns backups?]' >>"$SRS"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/srs.bak" "$SRS"
pass "unresolved [NEEDS CLARIFICATION] is caught"

mv "$PROJECT/docs/checklists/pre-execution.md" "$TMP/pre-execution.bak"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
mv "$TMP/pre-execution.bak" "$PROJECT/docs/checklists/pre-execution.md"
pass "missing pre-execution checklist is caught"

mv "$PROJECT/docs/checklists/web-launch.md" "$TMP/web-launch.bak"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
mv "$TMP/web-launch.bak" "$PROJECT/docs/checklists/web-launch.md"
pass "missing web launch checklist is caught"

UIUX="$PROJECT/docs/09-uiux-spec.md"
cp "$UIUX" "$TMP/uiux.bak"
perl -ni -e 'print unless /^## 14\. SEO, share metadata and branding/' "$UIUX"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/uiux.bak" "$UIUX"
pass "missing web launch anchor in the UI/UX spec is caught"

SAD="$PROJECT/docs/04-sad.md"
cp "$SAD" "$TMP/sad.bak"
perl -ni -e 'print unless /^### 1\.1 Current state \(as-is baseline\)/' "$SAD"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/sad.bak" "$SAD"
pass "missing as-is baseline anchor in the SAD is caught"

cp "$PROJECT/docs/00-index.md" "$TMP/index-anchor.bak"
perl -ni -e 'print unless /^### 2\.6 Verification coverage map/' "$PROJECT/docs/00-index.md"
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
cp "$TMP/index-anchor.bak" "$PROJECT/docs/00-index.md"
pass "missing verification coverage map anchor is caught"

bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet >/dev/null || fail "validate-docs should pass again after restoring"
pass "restored project passes again"

# ---------------------------------------------------------------------------
echo "== Validate: secrets hygiene =="
git -C "$PROJECT" init -q
git -C "$PROJECT" config user.email "test@example.com"
git -C "$PROJECT" config user.name "Test"
git -C "$PROJECT" add -A
touch "$PROJECT/.env"
git -C "$PROJECT" add -f .env
expect_exit 1 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet
rm -f "$PROJECT/.env"
git -C "$PROJECT" rm --cached -q .env
bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --quiet >/dev/null || fail "validate-docs should pass after untracking .env"
pass "tracked .env is caught; untracked .env is fine"

# ---------------------------------------------------------------------------
echo "== Validate: usage errors exit 2 =="
expect_exit 2 bash "$ROOT/scripts/validate-docs.sh" "$TMP/does-not-exist" --quiet
expect_exit 2 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --bogus-flag
expect_exit 2 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --stage 5 --quiet
expect_exit 2 bash "$ROOT/scripts/validate-docs.sh" "$PROJECT" --include nope.md --quiet
expect_exit 2 bash "$ROOT/scripts/review-digest.sh" "$PROJECT" --stage 0
pass "usage errors and invalid scope/stage arguments exit 2"

# ---------------------------------------------------------------------------
echo "== Preflight: execution readiness =="
expect_exit 1 bash "$ROOT/scripts/preflight.sh" "$PROJECT" --quiet
assert_contains "$TMP/out.txt" "Result: NOT READY"
perl "$ROOT/tests/regression.pl" "$PROJECT" "$LEAN" "$TMP"

echo "All smoke tests passed."
