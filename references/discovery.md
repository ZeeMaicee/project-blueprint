# Discovery Question Bank

Use this in Phase 0. Ask in the user's language, in small rounds (max ~8 questions per round). Offer a recommended default for every technical question and let the user accept it.

Never invent answers for: data sensitivity, compliance, budget, timeline, or deploy target.

## Round 1 — Business and users

1. What problem does this project solve, and for whom?
2. What are the top 3 business outcomes or success metrics?
3. Who are the users (roles/personas), and roughly how many?
4. What is the deadline or key milestone?
5. Any team or budget constraints?

## Round 2 — Scope and data

6. Which features are must-have for v1, and which can wait?
7. What data will be stored? Any personal, financial, health, or regulated data?
8. Any compliance requirements (UU PDP, GDPR, PCI-DSS, HIPAA, ISO 27001)?
9. Expected scale: users, requests per day, data volume, growth?
10. Availability target (e.g., 99.9%) and acceptable downtime?

## Round 3 — Tech stack (must be explicit)

11. Frontend: framework, styling, state management?
12. Backend: language/framework, API style (REST, GraphQL, tRPC)?
13. Database: engine, hosting, ORM? (3NF/BCNF normalization is required)
14. Auth: provider (self-hosted, Auth0, Clerk, Supabase Auth, ...)? Is MFA required?
15. Hosting: cloud/provider, region, containers, serverless, or VPS?
16. CI/CD: GitHub Actions, GitLab CI, or other?
17. Observability: logging, metrics, alerting, error tracking?
18. Backup and DR: storage targets, offsite location, immutable/offline option?

If the user has no preference, propose one stack with a one-line reason per choice and ask for approval before scaffolding.

## Round 4 — Delivery

19. Team size and roles?
20. Repository structure: monorepo or separate repos?
21. Environments: dev, staging, production?
22. Release strategy preference (rolling, blue-green, canary)?
23. Any existing systems or third parties to integrate with?

## Output

Record the answers in the "Project brief" section of `docs/00-index.md`, then confirm the summary with the user before scaffolding.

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
