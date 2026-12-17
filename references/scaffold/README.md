# {{PROJECT_NAME}}

[Fill: one-paragraph description of what this project is and who it serves.]

## Quick start

```sh
# Install
[Fill]

# Run development
[Fill]

# Run tests
[Fill]
```

## Documentation

| Document | Purpose |
|---|---|
| `docs/00-index.md` | Brief, trackers, gates |
| `docs/01-brd.md` → `docs/14-drp.md` | Full project documentation |
| `docs/agents/` | Vibe coding pack: agent roles, workflow, standards |
| `docs/phases/` | Phase plan and progress |

Start with `docs/00-index.md`, then `docs/agents/00-project-rules.md` and `docs/agents/15-workflow.md`.

## Tech stack

| Layer | Choice |
|---|---|
| Frontend | [Fill] |
| Backend | [Fill] |
| Database | [Fill] |
| Hosting | [Fill] |
| Auth | [Fill] |

## Security

- Never commit `.env` or secrets. Use `.env.example` and a secret manager.
- MFA for privileged accounts; production and backup access are separate.
- Backups follow 3-2-1-1-0 with restore drills (0 errors).
- No deploy without Gate 2; no done without Gate 3.

## Agent instructions

See `AGENTS.md` and `docs/agents/00-project-rules.md`.

## License

[Fill: license or "Private — all rights reserved".]
