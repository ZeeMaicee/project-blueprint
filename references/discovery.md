# Discovery Question Bank

Use this in Phase 0. Ask in the user's language, in rounds that fit the portable question contract in `references/question-tools.md`.

## How to ask

1. **Use the harness's structured question tool when available.** OpenCode `question`, Claude Code `AskUserQuestion`, Codex `request_user_input`, Antigravity `ask_question`, Gemini CLI `ask_user`, GitHub Copilot `askQuestions`, Cursor `AskQuestion`, Cline/Roo/Kilo `ask_followup_question`, or any other multiple-choice prompt tool. See `references/question-tools.md` for the field mapping.
2. **One round = one tool call.** Every round below holds at most 3 questions, the strictest per-call limit (Codex). Wait for the answers, then run the next round.
3. **Portable limits:** header ≤12 characters, 2–3 options for single-select questions, 2–4 options for multi-select questions, option label 1–5 words, recommended option first with `(Recommended)`, and a one-line description per option.
4. **Translate** every header, question, option label, and description into the user's language.
5. **Free text is always allowed.** OpenCode, Claude Code, Antigravity, Cursor, and Copilot add a free-text option automatically, so never add an `Other` option yourself. On Codex, add an `Other` option only when you need a free-text escape, or omit `options` for a free-form question.
6. **Multi-select questions** (marked in the heading): pass the harness multi-select flag (`multiple`, `multiSelect`, `is_multi_select`, `allow_multiple` / `allowMultiple`). On tools without multi-select (Codex, Cline/Roo/Kilo), ask that round as a plain-text checklist.
7. **No structured tool, or the tool fails?** Ask the same round as a numbered plain-text list (format in `references/question-tools.md`) and accept free-form answers.
8. **Fast path:** if the user says "use recommended defaults" (or similar), record the recommended option for every remaining question, show the summary, and continue.
9. **Never invent answers** for data sensitivity, compliance, budget, timeline, or deploy target. If the user skips a question, re-ask it or mark it open in `docs/00-index.md`.
10. **Free-text questions** (problem statement, custom features) still get preset options, but invite the user to type their own answer.

## Round 1A — Business and users

### Q1.1 — Project type

- header: `Project type`
- question: `What kind of project are we building?`
- options:
  - `Web app` — Browser-based app with frontend and backend.
  - `Mobile app` — Android/iOS app, with or without a backend.
  - `API, CLI or desktop` — Backend API, command-line, or desktop tool.

### Q1.2 — Primary users

- header: `Main users`
- question: `Who are the primary users?`
- options:
  - `Internal team` — Employees or internal team members.
  - `Businesses / developers` — SMBs, B2B customers, or technical API users.
  - `Consumers (B2C)` — General public users.

### Q1.3 — Main problem

- header: `Main goal`
- question: `What problem should this project solve?`
- options:
  - `Operational efficiency` — Reduce manual work and record keeping.
  - `Sales & growth` — Reach customers or increase sales.
  - `Data & collaboration` — Manage data cleanly or coordinate team work.

## Round 1B — Timeline and scale

### Q1.4 — Target release

- header: `Release`
- question: `When is the target for v1?`
- options:
  - `Under 1 month` — Ship v1 within four weeks.
  - `1–3 months` — Typical v1 timeline.
  - `Over 3 months` — Longer build; phase it carefully.

### Q1.5 — Initial scale

- header: `Scale`
- question: `What is the expected initial scale?`
- options:
  - `Small (< 100)` — Under 100 initial users.
  - `Medium (100–10k)` — Hundreds to ten thousand users.
  - `Large (10k+)` — More than ten thousand users.

## Round 2A — Scope, data, and compliance

All three questions are multi-select. If the active tool has no multi-select flag (for example Codex `request_user_input`), ask this round as a plain-text checklist with "Select all that apply."

### Q2.1 — Core features (multi-select)

- header: `v1 features`
- question: `Which features are must-have for v1?`
- options:
  - `Login & users` — User accounts, roles, and access control.
  - `Core data CRUD` — Create, view, edit, and delete the main records.
  - `Dashboard & reports` — Summary views, charts, and exportable reports.
  - `Notifications & integrations` — Email/WA notifications, payments, external APIs.

### Q2.2 — Sensitive data (multi-select)

- header: `Sensitive`
- question: `What sensitive data will be stored?`
- options:
  - `None` — Public or internal non-sensitive data only.
  - `Personal data` — Names, emails, phones, addresses (UU PDP applies).
  - `Payment data` — Card data or financial transactions (PCI-DSS).
  - `Health data` — Medical records or other special-category data.

### Q2.3 — Compliance (multi-select)

- header: `Compliance`
- question: `Which compliance requirements apply?`
- options:
  - `None` — No formal compliance regime applies.
  - `UU PDP / GDPR` — Personal-data privacy regulation.
  - `PCI-DSS` — Payment card data handling.
  - `HIPAA` — Protected health information.

## Round 2B — Availability

### Q2.4 — Availability target

- header: `Availability`
- question: `What uptime target is needed?`
- options:
  - `99.9% (Recommended)` — Standard production uptime.
  - `99%` — Best effort, non-critical service.
  - `99.99%` — Mission-critical, high availability.

## Round 3A — Application and data stack

If the user has no preference, propose one stack based on the project type with a one-line reason per choice and mark it `(Recommended)`; move the `(Recommended)` marker to the option that fits the chosen stack. Unlisted stacks (for example Laravel, Bun/Hono, Rust) can be typed via free text.

### Q3.1 — Frontend

- header: `Frontend`
- question: `Which frontend stack do you want?`
- options:
  - `Next.js (React) (Recommended)` — Full-stack React framework with SSR.
  - `React (Vite SPA)` — Client-side SPA, simpler hosting.
  - `Vue / Nuxt / SvelteKit` — Alternative component frameworks.

If the project is mobile, ask `Which mobile framework do you want?` with `React Native (Expo) (Recommended)`, `Flutter`, and `Native (Swift/Kotlin)` instead. If the project is API/CLI only, skip this question and record "None — API/backend only".

### Q3.2 — Backend

- header: `Backend`
- question: `Which backend stack do you want?`
- options:
  - `Node.js (NestJS / Express)` — Same language as a JS frontend.
  - `Go (Chi / Gin)` — Simple, fast, low memory.
  - `Python (FastAPI / Django)` — Fast to build, rich ecosystem.

### Q3.3 — Database

- header: `Database`
- question: `Which database engine do you want?`
- options:
  - `PostgreSQL (Recommended)` — Relational, 3NF/BCNF friendly, strong ecosystem.
  - `MySQL / MariaDB / SQLite` — Familiar relational alternatives.
  - `MongoDB or other NoSQL` — Document or non-relational store.

## Round 3B — Auth, hosting, and CI/CD

### Q3.4 — Authentication

- header: `Auth`
- question: `Which auth approach do you want?`
- options:
  - `Auth.js / NextAuth (Recommended)` — Self-hosted auth for JS frameworks.
  - `Managed (Clerk / Auth0 / Supabase)` — Hosted auth with less maintenance.
  - `Keycloak (self-hosted)` — Self-hosted identity server, SSO-ready.

### Q3.5 — Hosting

- header: `Hosting`
- question: `Where will the app be hosted?`
- options:
  - `Vercel / Netlify / Cloudflare (Recommended)` — Managed edge hosting for web apps.
  - `VPS (Hetzner / DigitalOcean)` — Full control, low monthly cost.
  - `Cloud (AWS / GCP / Azure)` — Managed services for scale and compliance.

### Q3.6 — CI/CD

- header: `CI/CD`
- question: `Which CI/CD platform do you want?`
- options:
  - `GitHub Actions (Recommended)` — Built into GitHub repositories.
  - `GitLab CI` — Built into GitLab repositories.
  - `Not sure` — Use the default for the chosen host.

## Round 3C — Monitoring and backup

### Q3.7 — Observability

- header: `Monitoring`
- question: `Which observability setup do you want?`
- options:
  - `Sentry + Grafana Cloud (Recommended)` — Hosted errors, traces, and dashboards.
  - `Sentry + self-hosted stack` — Self-hosted Prometheus and Grafana.
  - `Cloud-native` — CloudWatch or Cloud Monitoring.

### Q3.8 — Backup and DR

- header: `Backup & DR`
- question: `Which backup and DR setup do you want?`
- options:
  - `Cloud snapshots + S3 lock (Recommended)` — Snapshots plus an object-lock bucket (3-2-1-1-0).
  - `Managed DB backups` — Provider backups plus an immutable bucket.
  - `Self-hosted + offline drive` — Own server plus rotated offline media.

## Round 4 — Optional skill integrations

Ask after the tech stack rounds and before delivery. See `references/integrations.md` for install steps, prerequisites, and how each skill is used in the workflow. Ask both questions in one call (2 questions). Skip Q4.1 for API-only/CLI projects and record "Not relevant" in `docs/00-index.md`.

### Q4.1 — UI/UX Pro Max (only if the project has a UI)

- header: `UI/UX skill`
- question: `Install and use the ui-ux-pro-max skill for UI/UX design?`
- options:
  - `Yes, install & use (Recommended)` — Install into the harness skills directory; use it for 09-uiux-spec.md and UI phases.
  - `Yes, already installed` — Verify the existing installation and use it as-is.
  - `No, skip` — Build 09-uiux-spec.md from the built-in template only.

### Q4.2 — Security Audit (always)

- header: `Security`
- question: `Install and use the Cloudflare security-audit skill for security reviews?`
- options:
  - `Yes, install & use (Recommended)` — Install into the harness skills directory; use it for the threat model and Gate 2 audit evidence.
  - `Yes, already installed` — Verify the existing installation and use it as-is.
  - `No, skip` — Use the built-in Gate 2 checklist only.

## Round 5A — Team and environments

### Q5.1 — Team size

- header: `Team size`
- question: `How big is the team?`
- options:
  - `Solo (Recommended)` — One developer; keep process lightweight.
  - `2–5 people` — Small team; light coordination.
  - `6+ people` — Larger team; explicit handoffs matter.

### Q5.2 — Repository layout

- header: `Repo layout`
- question: `Monorepo or separate repositories?`
- options:
  - `Monorepo (Recommended)` — One repository for app and packages.
  - `Separate repositories` — One repo per service or app.
  - `Not sure` — Use the recommended default.

### Q5.3 — Environments

- header: `Environments`
- question: `Which environments do you need?`
- options:
  - `Dev + staging + prod (Recommended)` — Full promotion path before release.
  - `Dev + production` — Two environments, lighter setup.
  - `Dev only for now` — Single environment to start.

## Round 5B — Release strategy

### Q5.4 — Release strategy

- header: `Release`
- question: `Which release strategy do you prefer?`
- options:
  - `Simple recreate (Recommended)` — Stop, replace, start; simplest for small apps.
  - `Rolling` — Replace instances gradually with no downtime.
  - `Blue-green / canary` — Two environments or gradual traffic shifts.

## Round 5C — Web visibility and conversion (only if the project has a web UI)

Ask only when the project has a web UI (for example Q1.1 is `Web app` or a public-facing site). For API/CLI/mobile-only/desktop-only projects, skip Rounds 5C and 5D and record "N/A — no web UI" for the web launch fields. If the project has a UI but is private/internal, still ask Q5.6 and Q5.7.

### Q5.5 — Search visibility

- header: `Search`
- question: `Should search engines index the public pages?`
- options:
  - `Public and indexed (Recommended)` — Public pages meant to rank on Google.
  - `Private / internal` — Login-only or internal tool; use noindex.
  - `Mixed (public + app)` — Public marketing pages plus a private app.

### Q5.6 — Conversion goal

- header: `Goal`
- question: `What is the primary action visitors should take?`
- options:
  - `Contact or lead` — WhatsApp, email, or contact form inquiries.
  - `Purchase or order` — Checkout, cart, or order form.
  - `Sign up or book` — Account registration, booking, or demo request.

### Q5.7 — Contact channel

- header: `Contact`
- question: `Which contact channel should be easy to find?`
- options:
  - `WhatsApp` — Tap-to-chat link with a monitored number.
  - `Email or form` — Contact form and/or email address.
  - `No contact channel` — Product has no visitor contact path.

## Round 5D — Web measurement (only if the project has a web UI)

### Q5.8 — Analytics

- header: `Analytics`
- question: `Which analytics setup do you want from launch?`
- options:
  - `Privacy-friendly (Recommended)` — Cookieless tool such as Plausible or Umami.
  - `Google Analytics 4` — GA4 with a consent banner when required.
  - `None for now` — No analytics at launch; record the gap.

## Round 6 — Project identity (plain text)

Ask in normal chat (free-form):

1. Project name (display name and folder slug)?
2. Where should the project folder be created?

## Output

Record all answers in the "Project brief" section of `docs/00-index.md`, including the tech stack decision table and the Integrations table (status of `ui-ux-pro-max` and `security-audit`). Record the Round 5C–5D answers in the brief's Web presence, Primary conversion goal, Contact channel, and Analytics rows (or "N/A — no web UI") and use them to fill `09-uiux-spec.md` §4–§6 and §14–§15, `03-srs.md` NFR-13–NFR-16, and `11-test-plan.md` §9, then confirm the summary with the user before scaffolding.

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
