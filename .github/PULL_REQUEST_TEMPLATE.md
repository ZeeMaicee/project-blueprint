# Pull request

## Summary

<!-- What changed and why? -->

## Type

- [ ] Skill instructions / workflow
- [ ] Document or agent template
- [ ] Script / validator / tests
- [ ] Repository docs / CI

## Testing

- [ ] `bash -n scripts/scaffold.sh scripts/validate-docs.sh scripts/preflight.sh tests/smoke.sh`
- [ ] `bash tests/smoke.sh`
- [ ] `npx --yes markdownlint-cli2@0.24.2 "**/*.md" "#node_modules"`
- [ ] Not applicable (explain why)

## Checklist

- [ ] Templates remain ready to fill (`[Fill]` placeholders, no bare outlines).
- [ ] No secrets or `.env` files included.
- [ ] `CHANGELOG.md` updated (for user-visible changes).
- [ ] Gate IDs and cross-references are consistent.
