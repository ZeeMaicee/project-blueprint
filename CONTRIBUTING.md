# Contributing

Thanks for considering a contribution to Project Blueprint.

## Ways to contribute

- Report bugs or unclear instructions via GitHub issues (use the templates).
- Propose improvements to templates, references, gates, or scripts.
- Send focused pull requests; keep unrelated changes in separate PRs.

## Local checks

Requirements: `bash`, `perl`, `git`. Lint also requires Node.js/npx, ShellCheck and xmllint.

```sh
for file in scripts/*.sh tests/*.sh; do bash -n "$file" || exit 1; done
for file in scripts/lib/*.pm scripts/lib/*.pl tests/*.pl; do perl -Iscripts/lib -c "$file" || exit 1; done
shellcheck scripts/*.sh tests/*.sh
bash tests/smoke.sh
npx --yes html-validate@9.7.1 site/index.html site/id/index.html site/404.html
xmllint --noout site/sitemap.xml site/assets/favicon.svg
npx --yes markdownlint-cli2@0.24.2 "**/*.md" "#node_modules"
```

CI runs the same checks. Run them before opening a PR. `bash scripts/doctor.sh` checks that the skill files, templates, and required tools are present; add a project path to also check that project's mode, output language, and validator result.

## Editing rules

- **Skill instructions** live in `SKILL.md`; keep it concise and link to `references/` instead of duplicating long content.
- **Templates** (`references/document-templates/`, `references/vibe-coding/`, `references/checklists/`, `references/scaffold/`) must remain ready to fill: use `[Fill]` / `[Fill: ...]` placeholders, never a bare outline.
- Keep template headings canonical English; documents can be filled in the user's language.
- Do not duplicate canonical documents in index files (`02-architecture.md`, `19-deployment.md`).
- Security hard rules in `references/security-baseline.md` and `references/security-gates.md` are non-negotiable; changes there need a clear rationale.
- **Question bank** (`references/discovery.md`) must follow `references/question-tools.md` and pass `perl tests/check-question-bank.pl references/discovery.md`: at most 3 questions per round, header ≤12 characters, 2–3 options (2–4 for multi-select), 1–5 word labels, no hardcoded `Other`.
- Never commit secrets, `.env` files, or personal data.
- When generated output changes (scaffold files, script behavior), update `tests/smoke.sh` and run it.
- Keep `QUICKSTART.md`, `QUICKSTART.id.md`, and `references/glossary.md` in sync with user-facing workflow changes; any new script must also be checked by `scripts/doctor.sh`.
- Update `CHANGELOG.md` under `[Unreleased]` or the upcoming version.

## Commit and PR style

- Use short, imperative commit subjects (e.g. `Add clarify workflow`, `Fix scaffold FORCE handling`).
- Keep each commit focused; describe the "why" in the PR body.
- PRs should state what changed, how it was tested, and any migration impact for existing generated projects.
- By contributing, you agree that your contributions are licensed under the MIT License (see `LICENSE`).
