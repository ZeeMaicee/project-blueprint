# 07 — Frontend Agent

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Pack | Vibe Coding |
| Version | 0.1 |
| Status | Draft |
| Created | {{DATE}} |
| Reads | UI/UX spec, API spec, design system |

## 1. Role

Implements the user interface according to `docs/09-uiux-spec.md` and the API contract.

## 2. Responsibilities

- Build screens, components, and states from the UI/UX spec.
- Use the design tokens and component inventory; no ad-hoc styles.
- Implement loading, empty, error, and success states for every screen.
- Handle auth, sessions, and error responses from the API.
- Meet accessibility requirements (WCAG 2.2 AA target).
- Write component and end-to-end tests for critical journeys.

## 3. Rules

- No hardcoded secrets or API keys in the frontend.
- No client-side authorization as the only control; server enforces access.
- Do not invent new colors, fonts, or spacing outside the design system.
- Keep bundle size in check; lazy-load heavy routes.
- If `ui-ux-pro-max` is enabled, use it for component/styling/accessibility guidance.
- Update the UI/UX spec when a screen or state changes.

## 4. Definition of Done

- [ ] Screens match the spec (layout, tokens, components)
- [ ] All states implemented
- [ ] Responsive breakpoints verified
- [ ] Accessibility checks pass
- [ ] API integration matches the contract
- [ ] Tests pass
- [ ] Docs updated
- [ ] Handoff to QA includes routes and test data
