# 17 — Coding Standard

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Related | LLD |

## 1. Language and tooling

| Item | Value |
|---|---|
| Language(s) | [Fill] |
| Formatter | [Fill] |
| Linter | [Fill] |
| Type checking | [Fill] |
| Package manager | [Fill] |
| Runtime version | [Fill] |

## 2. Naming

| Element | Convention |
|---|---|
| Files/folders | [Fill: kebab-case / snake_case] |
| Variables/functions | [Fill: camelCase / snake_case] |
| Types/classes | [Fill: PascalCase] |
| Constants | [Fill: UPPER_SNAKE_CASE] |
| Database tables | [Fill: snake_case plural] |

## 3. Code rules

### 3.1 Efficient code — write the smallest readable change

Bloated, generic "AI-looking" code is a defect, not a style preference. Default to the smallest clear implementation that satisfies the task, its acceptance criteria, and the security rules.

Before writing:

- Search the repository for an existing function, component, type, query, or pattern and reuse or extend it; never create a near-duplicate.
- Check the standard library, language features, framework helpers, and existing dependencies first; hand-roll only when they cannot do the job cleanly.
- Prefer editing an existing file over adding a new one. No pass-through wrappers, one-function files, generic `utils`/`helpers` grab-bags, or abstraction layers built for a single caller.
- Do not add configuration flags, options, layers, or "future use" code that no current requirement needs.
- Plan the data flow before typing: choose the simplest data structure and algorithm; avoid unnecessary loops, copies, repeated queries (N+1), and derived state.

While writing:

- Delete more than you add when a change removes duplication or dead code, but do not reformat or rewrite unrelated working code.
- Keep functions short and flat (early returns over nested branches); use clear names instead of long comments.
- Comments explain only non-obvious *why*. No narrating comments (`// loop through items`), banner comments, or commented-out code.
- No defensive boilerplate that hides errors (empty `catch`, redundant checks after validation). Validate once at the boundary and handle errors there.
- Match existing project idioms, naming, and formatting; avoid "AI style": generic names, exhaustive docblocks on trivial code, placeholder stubs, or newly invented patterns.
- Remove unused imports, variables, files, flags, and dependencies in the same change. Never leave dead code "just in case".
- Concise is not cryptic: never trade away validation, error handling, typing, accessibility, security, or tests for fewer lines. No code golf.

Size trigger before marking a task Done:

- If a change adds roughly 150+ net new lines, a new file exceeds ~200 lines, or a function exceeds ~50 lines, stop and ask: can this be a reuse, a standard-library call, a simpler loop, or a smaller diff? Simplify, or record why the size is required in the task evidence.
- Report the net diff size (for example `git diff --stat`) in the phase evidence so bloat stays visible.
- During review and converge, treat duplicated logic, dead code, unused dependencies, and speculative abstractions as findings to fix in the same phase (not "later cleanup").

### 3.2 Non-negotiable code rules

- Small functions with one responsibility.
- Explicit error handling; no empty catch blocks.
- No magic numbers; name constants.
- No commented-out code or debug prints in main.
- Comments explain *why*, not *what*.
- Parameterized queries only.
- Validate input at boundaries.
- Log with structure; never log secrets or PII.

## 4. Commits and branches

| Item | Convention |
|---|---|
| Commit format | Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`) |
| Branch names | `feat/<slug>`, `fix/<slug>`, `docs/<slug>` |
| Commit size | One logical change |
| PR size | Small; ideally < 400 changed lines |
| PR description | What, why, evidence, risks |

## 5. Review rules

- Every change reviewed before merge.
- Tests and lint must pass in CI.
- No secrets in diffs; secret scanning enforced.
- Security-sensitive changes need the security agent's review.

## 6. Done criteria

- [ ] Formatter and linter pass
- [ ] Types pass
- [ ] Tests pass
- [ ] Commit message follows convention
- [ ] No secrets or debug code
- [ ] Diff is the smallest readable change (§3.1): reuse first, no dead or duplicated code, no speculative abstraction; size trigger reviewed
- [ ] Docs updated when behavior changes
