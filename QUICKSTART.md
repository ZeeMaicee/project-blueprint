# Project Blueprint — Quick Start

[Bahasa Indonesia](QUICKSTART.id.md) | English

New here? This is the short path from install to your first blueprint. It takes about five minutes to install the skill and answer the first questions. For the complete reference, see [README.md](README.md); for jargon and ID codes, see [references/glossary.md](references/glossary.md).

## What you get

Project Blueprint makes an AI coding agent design with you **before** it writes code. A finished blueprint contains:

- 14 project documents plus `docs/00-index.md` (or the Lean set for small projects).
- A 21-document vibe coding agent pack in `docs/agents/` plus `AGENTS.md`.
- Three checklists: requirements quality, execution readiness, and web launch readiness.
- A phased plan with traceable tasks, test-first order, security gates, the code-efficiency default (reuse first, smallest readable diff, no bloated "AI-looking" code), and an append-only project memory.

Every mode keeps the same security gates and user sign-off checkpoints.

## 3-step start

### 1. Install the skill

OpenCode (global, available in every project):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.config/opencode/skills/project-blueprint
```

Claude Code (global):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

Other harnesses: copy the folder into your skills directory (see the harness table in [README.md](README.md#install)).

### 2. Add the slash command (recommended)

OpenCode:

```sh
mkdir -p ~/.config/opencode/commands
cp ~/.config/opencode/skills/project-blueprint/commands/project-blueprint.md \
  ~/.config/opencode/commands/
```

Claude Code: copy `commands/project-blueprint.md` into `~/.claude/commands/`. Project-local alternatives are `.opencode/commands/` and `.claude/commands/`.

### 3. Start a blueprint

Open your project session and run one of these:

```text
/project-blueprint Mulai proyek baru: aplikasi manajemen stok untuk UMKM
/project-blueprint Start a new project: a booking web app for a small studio
/project-blueprint Document this existing repository and plan the next phases
```

Natural-language prompts work too, for example "gunakan skill project-blueprint untuk membuat PRD dan ERD aplikasi kasir". The command and the skill are plain Markdown; no extra runtime is required.

Check the installation whenever something looks off:

```sh
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh
```

The command prints `Result: OK` when the skill, templates, and required tools are present.

## What happens after you start

| Step | What the AI does | What you do |
|---|---|---|
| Round 0 | Asks the project mode (Q0.1) and output language (Q0.2) together | Pick a mode and `Bahasa Indonesia` or `English`; neither is guessed |
| Discovery | Asks short rounds of at most 3 questions with selectable options; records existing design, docs, code, stack, compliance, and web goals | Answer, type your own option, or reply `default` for recommended options in that round |
| Scaffold | Confirms the summary, creates `docs/`, `AGENTS.md`, `.env.example`, and checklists | Review the summary and the generated folder |
| Stage 1–3 | Fills one stage at a time: business scope → requirements & architecture → quality & delivery. After each stage: clarify, validator, digest, then a clear summary | Read the stage summary and findings, then approve, request changes, or initial decisions |
| Stage 4 | Writes the agent pack, phase plan, and requirements checklist; runs the full consistency check | Review the execution pack and the reviewer-owned requirements checklist |
| Execution readiness | Prepares the pre-execution checklist, then asks for `G1-14` confirmation | Confirm readiness; the AI must get `READY` from `preflight.sh` before coding |
| Build & ship | Executes one phase at a time, runs tests, updates memory, converges code and docs, then runs Gate 2 before deploy and Gate 3 after deploy | Approve phases, confirm evidence, and approve any change request |

The AI never presents all 14 documents at once, never starts coding before all four stages are Approved and `preflight.sh` returns `READY`, and never weakens a security gate.

## How to answer questions

- Use the selectable options when your harness shows them; free text is always accepted.
- Reply `default` to accept the recommended option for every question in the current round.
- Reply `default for the rest` to apply recommended options to all remaining rounds **except Round 4 (optional integrations) and Q0.2 (output language)**. In Indonesian, use `default untuk sisanya`.
- Questions without a recommended option still need your explicit answer: output language, existing design/docs/code, sensitive data, compliance, release timeline, deploy target, and optional integrations.
- Round 4 asks separately before installing `ui-ux-pro-max` or `security-audit`; silence or "default" never grants permission.

## Choose your path

| You want to… | Start with | What happens |
|---|---|---|
| Start from an idea | `/project-blueprint Start a new project: …` | Full or Lean discovery, then staged documents |
| Extend an existing repository | `/project-blueprint Document and extend this repo: …` (run from the repo root) | Existing files are skipped and never overwritten; current code, schema, API, and tests become the as-is baseline |
| Use an existing design or brand | Mention the Figma link, screenshots, or brand guide in your message | The existing design becomes the visual source of truth in `09-uiux-spec.md`; it is not redesigned |
| Continue previous work | `/project-blueprint Continue this blueprint` | Reads `docs/00-index.md`, checklists, and project memory, then names the next pending step |
| Create only specific documents | `/project-blueprint Write a PRD, ERD, and architecture for this idea` | Runs discovery, then fills the requested documents inside the staged workflow |
| Plan or execute a phase | `/project-blueprint Break the work into phases and prepare phase 1` | Checks Stage sign-offs, builds the phase plan, prepares readiness, and waits for `G1-14` |
| Check deploy readiness | `/project-blueprint Verify deploy readiness for this project` | Runs the consistency review, Gate 2 checks, and (for web UIs) the web launch checklist |

## When not to use

Skip Project Blueprint, or use Lean mode only, for a throwaway script or spike, a small fix in an existing repository, a project nobody will implement, a process your organization already mandates, legal certification or an uptime SLA, or an unattended pipeline with no human available to sign off. See [README.md](README.md#when-not-to-use) for the full list. To see a finished Lean-mode project before starting your own, read [`examples/link-checker`](examples/link-checker) and [`examples/README.md`](examples/README.md).

## Where everything lives

| Location | What it is |
|---|---|
| `docs/00-index.md` | Your dashboard: project brief, scope contract, stage sign-offs, decisions to confirm, coverage map, and gates |
| `docs/01-brd.md` … `docs/14-drp.md` | The project documents, filled in four ordered stages |
| `docs/agents/14-project-memory.md` | Append-only memory: decisions, lessons, constraints, and session handoffs |
| `docs/phases/` | Numbered phase files with tasks, acceptance criteria, and security checks |
| `docs/checklists/` | Requirements quality (reviewer-owned), pre-execution readiness, and web launch readiness |
| `AGENTS.md` | Instructions the AI reads first in every session on the generated project |

## Everyday commands

Set the two paths once; the scaffold prints both of them.

```sh
SKILL_DIR="$HOME/.config/opencode/skills/project-blueprint"
PROJECT_DIR="$HOME/projects/my-app"
```

| Task | Command |
|---|---|
| Check the installation or a project | `bash "$SKILL_DIR/scripts/doctor.sh" "$PROJECT_DIR"` |
| Scaffold a project | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My App" --mode full` |
| Scaffold a small project | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My App" --mode lean` |
| Validate the current stage | `bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage 1` |
| List assumptions and open questions | `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage 1` |
| Prepare execution readiness | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase phase-01-setup.md --prepare` |
| Check final readiness before coding | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase phase-01-setup.md` |
| Closeout check after every phase is Done | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| Check what a template upgrade would change | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run` |
| Refresh templates (edited files go to `*.blueprint-new`) | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"` |
| Trace requirements → tasks → tests → evidence | `bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict` |

## Troubleshooting

| Symptom | What to do |
|---|---|
| Questions appear as a numbered text list instead of selectable cards | Your harness has no structured question tool or the call failed; the fallback is expected. Reply with letters, labels, or your own answer |
| `default` did not answer the output language or an integration | Those questions have no default by design. Answer them explicitly |
| The scaffold left my existing `README.md`, `AGENTS.md`, or docs untouched | Existing files are preserved on purpose. Use `FORCE=1` only with explicit approval when you truly want to overwrite them |
| A fresh scaffold fails `validate-docs.sh` on placeholders | Expected: templates contain `[Fill: ...]` markers until the AI fills them |
| `preflight.sh` returns `NOT READY` | Read the first `ERROR:` line, fix that record, rerun the command. It never replaces user confirmation |
| `preflight.sh` says the active phase status is `Done` after the last phase | Run the closeout check: `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| `validate-docs.sh` warns `not a git repository` | Initialize Git in the project (`git init`) so tracked-secret checks and CI work |
| `doctor.sh` reports a missing file or tool | Re-clone the skill and install the missing requirement (`bash`, `perl`, or `git`) |
| I chose the wrong output language | Tell the AI explicitly; it updates `Output language` in `docs/00-index.md` and continues in the new language |
| I want fewer documents | Pick Lean mode in Round 0 or pass `--mode lean`. Upgrading later is a `CR-xx` change request |
| `upgrade.sh` writes `*.blueprint-new` files | Those files were edited after scaffolding or come from an older scaffold without `.project-blueprint.json`; the originals were left untouched. Merge by hand, then delete the `.blueprint-new` copy |
| `trace-report.sh --strict` fails on warnings | Add the missing trace (task tag, test case, BR → FR link) or run without `--strict` to see warnings only |

## Learn more

- [README.md](README.md) — full feature, mode, install, and command reference.
- [references/glossary.md](references/glossary.md) — plain-language map of documents, IDs, gates, markers, and statuses.
- [`examples/link-checker`](examples/link-checker) and [`examples/README.md`](examples/README.md) — a finished Lean-mode project you can read and verify with `validate-docs.sh`, `preflight.sh --closeout`, `trace-report.sh --strict`, and `upgrade.sh --dry-run`.
- [SKILL.md](SKILL.md) — the workflow the agent follows.
- [references/discovery.md](references/discovery.md) — the complete question bank.
- [references/consistency-check.md](references/consistency-check.md), [references/converge.md](references/converge.md), and [references/security-gates.md](references/security-gates.md) — quality and gate details.
