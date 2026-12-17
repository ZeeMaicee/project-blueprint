# Discovery Question Bank

Use this in Phase 0. Ask in the user's language, in rounds of 2–5 questions.

## How to ask

1. **Use the harness's structured question tool when available.** Questions then appear as selectable options in the user's input box.
   - OpenCode: the `question` tool.
   - Claude Code: the `AskUserQuestion` tool.
   - Other harnesses: any multiple-choice prompt tool.
2. **Translate** every header, question, and option label/description into the user's language before asking.
3. **Options rules**
   - Keep the `header` short (2–4 words) and the `question` to one sentence.
   - Give 2–5 concise options with a one-line `description` each.
   - Mark your suggested default with `(Recommended)` in the label when you have a sensible one.
   - The user must always be able to answer freely. OpenCode adds a free-text option automatically; add an explicit `Other` option only if the tool has no free-text path.
   - Use multi-select (`multiple: true`) for questions where more than one answer applies (compliance, features).
4. **One round per tool call.** Wait for the answers, then run the next round.
5. **No structured tool available?** Ask the same questions as a numbered plain-text list and accept free-form answers.
6. **Never invent answers** for data sensitivity, compliance, budget, timeline, or deploy target. If the user skips a question, re-ask it or mark it open in `docs/00-index.md`.
7. **Free-text questions** (problem statement, custom features) still get preset options, but invite the user to type their own answer.

## Round 1 — Business and users

### Q1.1 — Project type

- header: `Project type`
- question: `What kind of project are we building?`
- options:
  - Web app — Web application with frontend and backend
  - API / backend service — API for web, mobile, or partners
  - Mobile app — Android/iOS application
  - Desktop / CLI — Desktop or command-line tool

### Q1.2 — Primary users

- header: `Main users`
- question: `Who are the primary users?`
- options:
  - Internal team — Employees or internal team members
  - Small business / SMB — Small business owners and staff
  - General consumers (B2C) — Public users
  - Developers / technical — Technical users via API or SDK

### Q1.3 — Main problem

- header: `Main goal`
- question: `What problem should this project solve?`
- options:
  - Operational efficiency — Reduce manual work and record keeping
  - Sales & marketing — Reach customers or increase sales
  - Data management — Store and manage data cleanly
  - Team collaboration — Coordinate team work and workflows

### Q1.4 — Target release

- header: `Release target`
- question: `When is the target for v1?`
- options:
  - Under 1 month
  - 1–3 months
  - 3–6 months
  - Over 6 months

### Q1.5 — Initial scale

- header: `Initial scale`
- question: `What is the expected initial scale?`
- options:
  - Small (< 100 users)
  - Medium (100–10,000 users)
  - Large (10,000–100,000 users)
  - Very large (> 100,000 users)

## Round 2 — Scope, data, and compliance

### Q2.1 — Core features (multi-select)

- header: `v1 features`
- question: `Which features are must-have for v1?`
- options:
  - Login & user management
  - Core data CRUD
  - Dashboard & reports
  - Notifications (email/WA)
  - Import/export data
  - External integrations (payments, etc.)

### Q2.2 — Sensitive data (multi-select)

- header: `Sensitive data`
- question: `What sensitive data will be stored?`
- options:
  - None — Public or internal data only
  - Personal data — Names, emails, phones, addresses (UU PDP applies)
  - Payment data — Cards or transactions (PCI-DSS)
  - Health data — Medical records (special-category data)

### Q2.3 — Compliance (multi-select)

- header: `Compliance`
- question: `Which compliance requirements apply?`
- options:
  - None
  - UU PDP (Indonesia)
  - GDPR
  - PCI-DSS
  - HIPAA

### Q2.4 — Availability target

- header: `Availability`
- question: `What uptime target is needed?`
- options:
  - 99% — Best effort
  - 99.9% — Standard production (Recommended)
  - 99.99% — Mission critical
  - Not sure — propose a default

## Round 3 — Tech stack (must be explicit)

If the user has no preference, propose one stack based on the project type with a one-line reason per choice and ask for approval via the same question tool.

### Q3.1 — Frontend

- header: `Frontend`
- question: `Which frontend stack do you want?`
- options:
  - Next.js (React) (Recommended)
  - React (Vite SPA)
  - Vue / Nuxt
  - SvelteKit
  - None — API/backend only

### Q3.2 — Backend

- header: `Backend`
- question: `Which backend stack do you want?`
- options:
  - Node.js (NestJS / Express)
  - Go (Chi / Gin)
  - Python (FastAPI / Django)
  - PHP (Laravel)
  - Bun (Hono)

### Q3.3 — Database

- header: `Database`
- question: `Which database engine do you want?`
- options:
  - PostgreSQL (Recommended)
  - MySQL / MariaDB
  - SQLite
  - MongoDB

### Q3.4 — Authentication

- header: `Auth`
- question: `Which auth approach do you want?`
- options:
  - Auth.js / NextAuth (self-hosted)
  - Clerk / Auth0 (managed)
  - Supabase Auth
  - Keycloak (self-hosted)
  - Custom JWT with MFA

### Q3.5 — Hosting

- header: `Hosting`
- question: `Where will the app be hosted?`
- options:
  - Vercel / Netlify
  - VPS (Hetzner / DigitalOcean)
  - AWS / GCP / Azure
  - Fly.io / Railway / Render
  - Supabase / Cloudflare

### Q3.6 — CI/CD

- header: `CI/CD`
- question: `Which CI/CD platform do you want?`
- options:
  - GitHub Actions (Recommended)
  - GitLab CI
  - Other / not sure

### Q3.7 — Observability

- header: `Observability`
- question: `Which observability setup do you want?`
- options:
  - Sentry + Grafana Cloud
  - Sentry + self-hosted Prometheus/Grafana
  - Cloud-native (CloudWatch / Cloud Monitoring)
  - Not sure — propose a default

### Q3.8 — Backup and DR

- header: `Backup & DR`
- question: `Which backup and DR setup do you want?`
- options:
  - Cloud snapshots + S3 with object lock (3-2-1-1-0)
  - Managed DB backups + immutable bucket
  - Self-hosted + offline drive
  - Not sure — propose a default

## Round 4 — Optional skill integrations

Ask after Round 3 (tech stack) and before Round 5 (delivery). See `references/integrations.md` for install steps, prerequisites, and how each skill is used in the workflow.

### Q4.1 — UI/UX Pro Max (only if the project has a UI)

Ask only when the project type is web, mobile, or desktop with a UI. For API-only or CLI projects, record "Not relevant" in `docs/00-index.md` and skip.

- header: `UI/UX skill`
- question: `Install and use the ui-ux-pro-max skill for UI/UX design?`
- options:
  - Yes — install & use (Recommended) — Install into the harness skills directory, then use it for 09-uiux-spec.md and UI phases
  - Yes — already installed — Use the existing installation without installing
  - No — use blueprint templates — Build 09-uiux-spec.md from the built-in template only

### Q4.2 — Security Audit (always)

- header: `Security audit`
- question: `Install and use the Cloudflare security-audit skill for security reviews?`
- options:
  - Yes — install & use (Recommended) — Install into the harness skills directory; use it for the threat model and Gate 2 audit evidence
  - Yes — already installed — Use the existing installation without installing
  - No — built-in checklist only — Skip the external audit; use the built-in Gate 2 checklist

## Round 5 — Delivery

### Q5.1 — Team size

- header: `Team size`
- question: `How big is the team?`
- options:
  - Solo (Recommended for a new project)
  - 2–5 people
  - 6–10 people
  - More than 10 people

### Q5.2 — Repository layout

- header: `Repo layout`
- question: `Monorepo or separate repositories?`
- options:
  - Monorepo (Recommended for solo/small teams)
  - Separate repositories
  - Not sure — propose a default

### Q5.3 — Environments

- header: `Environments`
- question: `Which environments do you need?`
- options:
  - Dev + staging + production (Recommended)
  - Dev + production only
  - Dev only for now

### Q5.4 — Release strategy

- header: `Release`
- question: `Which release strategy do you prefer?`
- options:
  - Simple recreate (Recommended for small apps)
  - Rolling
  - Blue-green
  - Canary

## Round 6 — Project identity (plain text if no option tool fits)

Ask in normal chat (free-form):

1. Project name (display name and folder slug)?
2. Where should the project folder be created?

## Output

Record all answers in the "Project brief" section of `docs/00-index.md`, including the tech stack decision table and the Integrations table (status of `ui-ux-pro-max` and `security-audit`), then confirm the summary with the user before scaffolding.

## Tech stack decision table

Fill this in the project brief. Every choice needs a reason.

| Layer | Choice | Reason | Alternatives considered |
|---|---|---|---|
| Frontend | | | |
| Backend | | | |
| Database | | | |
| Auth | | | |
| Hosting | | | |
| CI/CD | | | |
| Observability | | | |
| Backup/DR | | | |
