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
| Related | PRD, HLD, Web Launch Checklist |

> **User verification required (before UI phases).** The user must read and sign off on this document in `docs/00-index.md` §2 before UI implementation starts.

## 1. Design principles

- [Fill: e.g. clarity over density, one primary action per screen]
- [Fill: e.g. trust first — real proof over superlatives]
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
    HOME --> PRIVACY[Privacy policy]
    DASH --> LIST[Resource list]
    LIST --> DETAIL[Resource detail]
    DASH --> SETTINGS[Settings]
    HOME -.-> NF[404 Not found]
```

Every public page reachable from the navigation must appear here; include the privacy policy page and the 404 route (mark both with `[Fill]`/notes when they do not apply).

## 4. Page inventory, goals and CTAs

One page = one primary goal. Every page lists the exact primary CTA copy; generic labels such as "Mulai" or "Pelajari Lagi" are not allowed. Tracked by `docs/checklists/web-launch.md` WL-02 and WL-03.

| Page / route | Primary goal (buy / register / read / contact) | Primary CTA (exact copy) | Secondary actions | Primary audience |
|---|---|---|---|---|
| [Fill: /] | [Fill] | [Fill: e.g. "Beli Sekarang", "Lihat Harga", "Chat WhatsApp"] | [Fill] | [Fill] |
| [Fill: /pricing] | [Fill] | [Fill] | [Fill] | [Fill] |
| [Fill: /404] | Recover from a wrong or moved URL | [Fill: e.g. "Kembali ke Beranda"] | [Fill: search, contact] | All visitors |

## 5. Navigation, contact and trust

### 5.1 Global navigation

| Nav item | Destination route | Expected result when clicked |
|---|---|---|
| [Fill: Home] | [Fill: /] | [Fill] |
| [Fill] | [Fill] | [Fill] |

### 5.2 Contact channels

Place the chosen channel in the header, footer, and near the primary CTA. Use "N/A" when the product has no visitor contact path.

| Channel (WhatsApp / email / form) | Value or link | Placement (header / footer / near CTA) | Expected response time |
|---|---|---|---|
| [Fill] | [Fill: https://wa.me/... or mailto:...] | [Fill] | [Fill: e.g. < 1 business day] |

### 5.3 Trust and social proof

Replace empty claims ("terbaik", "terpercaya", "nomor 1") with real, verifiable proof. Keep the source and permission for each item.

| Claim | Evidence type (review / portfolio / product photo / number / case study) | Source and permission | Where shown |
|---|---|---|---|
| [Fill] | [Fill] | [Fill] | [Fill] |

## 6. Forms and confirmation

Ask only for necessary data, mark required fields, use visible labels, write specific error messages, and always show a confirmation after submit. Tracked by `docs/checklists/web-launch.md` WL-09 and WL-10.

| Form | Page | Fields (mark required `*`) | Validation and error message (what is wrong + how to fix) | Confirmation (what was received + response time + next step) |
|---|---|---|---|---|
| [Fill: Contact form] | [Fill] | [Fill: Name*, Email*, Message*] | [Fill: e.g. "Masukkan email yang valid, contoh nama@domain.com"] | [Fill: e.g. "Pesan diterima. Kami balas dalam 1×24 jam kerja."] |

Privacy policy link required near every form that collects personal data (WL-11).

## 7. Key user flows

### 7.1 Onboarding

```mermaid
flowchart LR
    S[Landing] --> R[Register] --> V[Verify email] --> O[Onboarding] --> D[Dashboard]
```

### 7.2 Core action

[Fill: step-by-step flow with screens and states.]

## 8. Screen states

Every screen must define:

| State | Design |
|---|---|
| Loading | [Fill: skeleton/spinner] |
| Empty | [Fill: message + action] |
| Error | [Fill: message + retry] |
| Success | [Fill; for form success include what was received, response time, and next step] |
| 404 Not found | [Fill: short explanation + link to home + search when the site has search + contact/primary CTA; never bare error text] |

## 9. Wireframes

| Screen | Link / file | Notes |
|---|---|---|
| [Fill] | [Fill: Figma/Excalidraw/description] | [Fill] |

## 10. Design system

### 10.1 Color tokens and contrast

No light-gray text on a white background. Body text contrast ≥ 4.5:1; large text, buttons, icons, and form controls ≥ 3:1 (WCAG 2.2 AA). Record the measured ratio for each pair.

| Token | Value | Usage | Paired background / text | Contrast ratio | Meets AA |
|---|---|---|---|---|---|
| --color-primary | [Fill] | Primary actions | [Fill] | [Fill: e.g. 5.2:1] | [Fill: Yes/No] |
| --color-danger | [Fill] | Destructive actions | [Fill] | [Fill] | [Fill] |
| --color-bg | [Fill] | Page background | [Fill] | [Fill] | [Fill] |
| --color-text | [Fill] | Body text | [Fill] | [Fill] | [Fill] |

### 10.2 Typography

| Style | Font | Size / line height | Usage |
|---|---|---|---|
| Heading 1 | [Fill] | [Fill] | Page title |
| Body | [Fill] | [Fill] | Paragraphs |
| Caption | [Fill] | [Fill] | Helper text |

### 10.3 Spacing and radius

[Fill: scale, e.g. 4/8/12/16/24/32 px; border radius tokens.]

## 11. Accessibility

- WCAG 2.2 AA target.
- Keyboard navigation for all interactive elements.
- Focus visible; text contrast ≥ 4.5:1 for body text and ≥ 3:1 for large text, buttons, icons, and form controls; no light-gray text on white.
- Labels tied to inputs; required fields marked; errors announced to screen readers.
- Informative images (products, diagrams, portfolio) have functional alt text; decorative images use empty alt; no filename-only alt such as `IMG_001`.
- Reduced-motion support.

## 12. Mobile and responsive

### 12.1 Breakpoints

| Breakpoint | Width | Layout |
|---|---|---|
| Mobile | < 640px | Single column |
| Tablet | 640–1024px | [Fill] |
| Desktop | > 1024px | [Fill] |

### 12.2 Real-device rules

- Test on at least one real phone (not only a desktop simulator or resized browser); record device model and OS in `docs/11-test-plan.md`.
- Touch targets at least 44×44 px with enough spacing.
- No horizontal scrolling, clipped menus, overlapping content, or text overflowing its container.
- The primary CTA and contact channel are reachable without pinch-zoom; menus open and close cleanly.
- Tracked by `docs/checklists/web-launch.md` WL-01 and WL-20.

## 13. Components

| Component | Variants | States | Notes |
|---|---|---|---|
| Button | primary/secondary/danger | default/hover/focus/disabled/loading | [Fill] |
| Input | text/select/textarea | default/focus/error/disabled | [Fill: label, required marker, error text] |
| Modal | sm/md/lg | open/closed | [Fill] |

## 14. SEO, share metadata and branding

One row per indexable page or page template. Use the pattern `<Page> | <Brand>` for titles. Tracked by `docs/checklists/web-launch.md` WL-12–WL-16.

| Page / route | Title tag (`<Page> \| <Brand>`) | Meta description (natural language, unique) | Open Graph image (path/URL, 1200×630) | Indexable? |
|---|---|---|---|---|
| [Fill: /] | [Fill: Harga Jasa Desain \| Namamu] | [Fill: one-sentence summary of the page] | [Fill: /og/home.png] | [Fill: Yes/No] |
| [Fill] | [Fill] | [Fill] | [Fill] | [Fill] |

Branding assets:

| Asset | Path / URL | Notes |
|---|---|---|
| Favicon (ICO/PNG/SVG) | [Fill: /favicon.ico] | Appears in browser tab |
| Apple touch icon | [Fill: /apple-touch-icon.png] | [Fill: 180×180] |
| Default Open Graph image | [Fill: /og/default.png] | Fallback for pages without a dedicated image |

## 15. Measurement and analytics

Analytics must be live in production on day one (WL-19). Include only privacy-respecting tracking that matches `docs/03-srs.md` and the privacy policy.

| Item | Value |
|---|---|
| Tool | [Fill: e.g. Plausible, Umami, GA4, none] |
| Consent approach | [Fill: cookieless / consent banner / N/A] |
| Conversion events | [Fill: e.g. `cta_whatsapp_click`, `form_submit`, `checkout_complete`] |
| Traffic sources to report | [Fill: e.g. organic search, social, direct, referral] |
| Exit / outbound pages to watch | [Fill] |
| Where the dashboard lives | [Fill: URL] |

Event table:

| Event name | Trigger | Page(s) | Purpose |
|---|---|---|---|
| [Fill: cta_whatsapp_click] | [Fill: click on "Chat WhatsApp" CTA] | [Fill] | [Fill] |

## 16. Internationalization

[Fill: languages, date/number formats, RTL support if needed.]

## 17. Open questions

| ID | Question | Owner |
|---|---|---|
| UX-Q-01 | [Fill] | [Fill] |

## Completion checklist

- [ ] Every key screen has one goal, a primary CTA, and states defined
- [ ] Contact channel placement and trust proof sources defined (or N/A)
- [ ] Forms include validation/error copy and confirmation content
- [ ] Contrast ratios, mobile real-device rules, and alt-text rules explicit
- [ ] Page titles, meta descriptions, Open Graph images, and favicon defined (or N/A)
- [ ] Analytics tool, events, and consent approach defined (or N/A)
- [ ] Status updated in `00-index.md`
