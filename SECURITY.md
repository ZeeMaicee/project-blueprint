# Security Policy

## Supported versions

The latest released version on the `master` branch receives fixes.

## Reporting a vulnerability

Please do not open a public issue for security vulnerabilities.

Report privately through GitHub Security Advisories:

<https://github.com/ZeeMaicee/project-blueprint/security/advisories/new>

Include:

- A description of the issue and its impact.
- Steps to reproduce or a proof of concept.
- Affected files/versions and any suggested fix.

Alternatively, use the "Report a vulnerability" button under the repository's **Security** tab.

This project is maintained on a best-effort basis; you will receive an acknowledgement as soon as possible.

## Scope

In scope:

- `scripts/scaffold.sh`, `scripts/validate-docs.sh`, and `tests/smoke.sh`
- Skill instructions and templates that could cause secrets to be committed, destructive actions, or unsafe default configurations

Out of scope:

- Vulnerabilities in projects generated from the templates. Those belong to the generated project; Project Blueprint provides a baseline and gates, not a guarantee.
- Third-party skills referenced as optional integrations (`ui-ux-pro-max`, `security-audit`). Report those to their respective maintainers.
- Issues in third-party AI coding harnesses.

## Secret handling

- Never commit `.env` files, credentials, tokens, keys, or personal data.
- Use `.env.example` for variable names only.
- Run `bash scripts/validate-docs.sh <project-dir>` before releases; it flags tracked `.env`-style files and tracked key-like files.
