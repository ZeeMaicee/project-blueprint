# 09 — UI/UX Specification

| Field | Value |
|---|---|
| Project | {{PROJECT_NAME}} |
| Document ID | UIUX |
| Version | 0.1 |
| Status | Draft |
| Owner | [Fill: designer/product] |
| Created | {{DATE}} |
| Last updated | {{DATE}} |
| Related | PRD, HLD |

> **User verification required (before UI phases).** The user must read and sign off on this document in `docs/00-index.md` §2 before UI implementation starts.

## 1. Design principles

- [Fill: e.g. clarity over density, one primary action per screen]
- [Fill]

## 2. Personas and jobs

| Persona | Main job | Key screens |
|---|---|---|
| [Fill] | [Fill] | [Fill] |

## 3. Sitemap

```mermaid
flowchart LR
    HOME[Home] --> AUTH[Auth]
    HOME --> DASH[Dashboard]
    DASH --> LIST[Resource list]
    LIST --> DETAIL[Resource detail]
    DASH --> SETTINGS[Settings]
```

## 4. Key user flows

### 4.1 Onboarding

```mermaid
flowchart LR
    S[Landing] --> R[Register] --> V[Verify email] --> O[Onboarding] --> D[Dashboard]
```

### 4.2 Core action

[Fill: step-by-step flow with screens and states.]

## 5. Wireframes

| Screen | Link / file | Notes |
|---|---|---|
| [Fill] | [Fill: Figma/Excalidraw/description] | [Fill] |

## 6. Design system

### 6.1 Color tokens

| Token | Value | Usage |
|---|---|---|
| --color-primary | [Fill] | Primary actions |
| --color-danger | [Fill] | Destructive actions |
| --color-bg | [Fill] | Page background |
| --color-text | [Fill] | Body text |

### 6.2 Typography

| Style | Font | Size / line height | Usage |
|---|---|---|---|
| Heading 1 | [Fill] | [Fill] | Page title |
| Body | [Fill] | [Fill] | Paragraphs |
| Caption | [Fill] | [Fill] | Helper text |

### 6.3 Spacing and radius

[Fill: scale, e.g. 4/8/12/16/24/32 px; border radius tokens.]

## 7. Components

| Component | Variants | States | Notes |
|---|---|---|---|
| Button | primary/secondary/danger | default/hover/focus/disabled/loading | [Fill] |
| Input | text/select/textarea | default/focus/error/disabled | [Fill] |
| Modal | sm/md/lg | open/closed | [Fill] |

## 8. Screen states

Every screen must define:

| State | Design |
|---|---|
| Loading | [Fill: skeleton/spinner] |
| Empty | [Fill: message + action] |
| Error | [Fill: message + retry] |
| Success | [Fill] |

## 9. Accessibility

- WCAG 2.2 AA target.
- Keyboard navigation for all interactive elements.
- Focus visible; color contrast >= 4.5:1 for body text.
- Labels tied to inputs; errors announced to screen readers.
- Reduced-motion support.

## 10. Responsive breakpoints

| Breakpoint | Width | Layout |
|---|---|---|
| Mobile | < 640px | Single column |
| Tablet | 640–1024px | [Fill] |
| Desktop | > 1024px | [Fill] |

## 11. Internationalization

[Fill: languages, date/number formats, RTL support if needed.]

## 12. Open questions

| ID | Question | Owner |
|---|---|---|
| UX-Q-01 | [Fill] | [Fill] |

## Completion checklist

- [ ] Every key screen has states defined
- [ ] Accessibility requirements explicit
- [ ] Status updated in `00-index.md`
