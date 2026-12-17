# Project Blueprint

A portable Agent Skill that turns a project idea into a documented, secure, sequentially executable plan — **before** code is written.

It generates a complete documentation suite, an `AGENTS.md` for AI agents, and a phased execution plan with mandatory security gates. Works with OpenCode, Claude Code, and any harness that supports the `SKILL.md` format.

## What it does

| Phase | Output |
|---|---|
| 0. Discovery | Project brief, confirmed tech stack, constraints, compliance |
| 1. Scaffold | `docs/` skeleton, `AGENTS.md`, `.env.example`, `.gitignore` |
| 2. Documents | 14 project documents + 21-doc vibe coding agent pack, fully filled, with user verification checklist |
| 3. Phase plan | Numbered phase files with tasks, acceptance criteria, security checks |
| 4. Execution | One phase at a time, verified before the next |
| 5. Pre-deploy gate | Reduce attack surface, harden access, visibility & recovery |
| 6. Post-deploy gate | Restore drill (0 errors), monitoring, runbook & DRP verified |

## Generated documents

| # | Document | File |
|---|---|---|
| 0 | Project Index & Trackers | `00-index.md` |
| 1 | Business Requirement Document | `01-brd.md` |
| 2 | Product Requirement Document | `02-prd.md` |
| 3 | Software Requirement Specification | `03-srs.md` |
| 4 | Software Architecture Document | `04-sad.md` |
| 5 | High-Level Design | `05-hld.md` |
| 6 | Low-Level Design | `06-lld.md` |
| 7 | Database Design Document (with ERD) | `07-ddd.md` |
| 8 | API Specification | `08-api-spec.md` |
| 9 | UI/UX Specification | `09-uiux-spec.md` |
| 10 | Technical Design Document | `10-tdd.md` |
| 11 | Test Plan | `11-test-plan.md` |
| 12 | Deployment Plan | `12-deployment-plan.md` |
| 13 | Operations Runbook | `13-operations-runbook.md` |
| 14 | Disaster Recovery Plan | `14-drp.md` |

## Vibe coding pack

Generated into `docs/agents/` alongside the project documents. It keeps multi-agent/vibe coding directed: each agent has a role, a handoff contract, and evidence requirements.

| # | Document | File |
|---|---|---|
| 0 | Pack index | `agents/README.md` |
| 1 | Project rules | `agents/00-project-rules.md` |
| 2 | System overview | `agents/01-system-overview.md` |
| 3 | Architecture index | `agents/02-architecture.md` |
| 4 | Orchestrator | `agents/03-orchestrator.md` |
| 5 | Planner agent | `agents/04-planner-agent.md` |
| 6 | Architect agent | `agents/05-architect-agent.md` |
| 7 | Backend agent | `agents/06-backend-agent.md` |
| 8 | Frontend agent | `agents/07-frontend-agent.md` |
| 9 | QA agent | `agents/08-qa-agent.md` |
| 10 | Debug agent | `agents/09-debug-agent.md` |
| 11 | Security agent | `agents/10-security-agent.md` |
| 12 | DevOps agent | `agents/11-devops-agent.md` |
| 13 | Reporter agent | `agents/12-reporter-agent.md` |
| 14 | Agent communication | `agents/13-agent-communication.md` |
| 15 | Project memory | `agents/14-project-memory.md` |
| 16 | Workflow | `agents/15-workflow.md` |
| 17 | Repository structure | `agents/16-repository-structure.md` |
| 18 | Coding standard | `agents/17-coding-standard.md` |
| 19 | Testing standard | `agents/18-testing-standard.md` |
| 20 | Deployment index | `agents/19-deployment.md` |
| 21 | Roadmap | `agents/20-roadmap.md` |

`agents/02-architecture.md` and `agents/19-deployment.md` are indexes that point to the canonical `04-sad.md`/`05-hld.md` and `12-deployment-plan.md`, so content is not duplicated.

## User verification before coding

The generated project includes a verification checklist in `docs/00-index.md` §2 (also echoed in `README.md`, `AGENTS.md`, and a banner on each key document). The AI must stop and ask the user to read and sign off before writing code.

| When | Documents the user must verify |
|---|---|
| Before coding (mandatory) | `01-brd.md`, `02-prd.md`, `03-srs.md`, `04-sad.md`, `07-ddd.md`, `08-api-spec.md`, `14-drp.md`, `agents/00-project-rules.md`, `agents/15-workflow.md`, `agents/20-roadmap.md` |
| Before UI phases | `09-uiux-spec.md` |
| Before QA | `11-test-plan.md` |
| Before deploy (Gate 2) | `12-deployment-plan.md` |

Sign-off is recorded in `docs/00-index.md` §2.3. If the user requests changes, the documents are updated and re-confirmed. Gate 1 (`G1-11`) and Gate 2 (`VR-10`) check this sign-off.

## Security built in

- **Backup 3-2-1-1-0**: 3 copies, 2 media types, 1 offsite, 1 immutable/offline, **0 restore errors**
- Production and backup access separated (different credentials, roles, accounts)
- MFA/2FA enforced for privileged accounts, cloud, repos, and backups
- Service accounts separated from user accounts, least privilege, rotatable
- `.env` never committed; secret manager + `.env.example` + secret scanning in CI
- Database normalized to 3NF/BCNF with documented exceptions
- Pre-deploy gate: **reduce attack surface**, **harden access**, **visibility & recovery**

## Optional skill integrations

During discovery (Round 4, after the tech stack and before delivery), the skill asks with interactive choices whether to install and use two third-party skills:

| Skill | Repository | Used for |
|---|---|---|
| UI/UX Pro Max | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Design system and UI/UX specification (`09-uiux-spec.md`), UI phases |
| Security Audit | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | Threat model draft, diff review, pre-deploy audit evidence (Gate 2) |

For each one you can choose **Yes — install & use**, **Yes — already installed**, or **No**. Nothing is installed without your explicit "yes". Details and install commands are in [`references/integrations.md`](references/integrations.md).

## Install

### OpenCode

Global (available in every project):

```sh
git clone https://github.com/<your-username>/project-blueprint.git \
  ~/.config/opencode/skills/project-blueprint
```

Project-local:

```sh
git clone https://github.com/<your-username>/project-blueprint.git \
  .opencode/skills/project-blueprint
```

You can also keep the repo anywhere and register it in `opencode.jsonc`:

```jsonc
{
  "skills": ["~/path/to/project-blueprint"]
}
```

### Claude Code

```sh
git clone https://github.com/<your-username>/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

### Other harnesses

Copy this folder into the harness skills directory (any harness that supports `SKILL.md` with YAML frontmatter). No runtime dependencies beyond `bash` and `perl` for the scaffold script.

## Usage

Trigger the skill in natural language, for example:

- "Mulai proyek baru: aplikasi manajemen inventaris untuk UMKM."
- "Buatkan PRD, ERD, dan arsitektur untuk project ini."
- "Pecah development jadi fase dan mulai fase 1."
- "Verifikasi kesiapan deploy aplikasi ini."

Or run the scaffold manually:

```sh
bash scripts/scaffold.sh /path/to/project "My Project"
```

## Repo structure

```text
project-blueprint/
├── SKILL.md
├── README.md
├── LICENSE
├── scripts/
│   └── scaffold.sh
└── references/
    ├── discovery.md
    ├── security-baseline.md
    ├── security-gates.md
    ├── phase-planning.md
    ├── integrations.md
    ├── vibe-coding/
    │   ├── README.md
    │   └── 00-project-rules.md ... 20-roadmap.md
    ├── scaffold/
    │   ├── AGENTS.md
    │   ├── README.md
    │   ├── .env.example
    │   └── gitignore
    └── document-templates/
        ├── 00-index.md
        └── 01-brd.md ... 14-drp.md
```

## Requirements

- `bash`
- `perl` (preinstalled on macOS and most Linux distributions)

## License

MIT — see [LICENSE](LICENSE).
