---
name: "KuralBot — Tamil Literary Digital Library"
description: "A calm, content-first Material 3 Expressive design system crafted for reading Thirukkural in Tamil and English on Android."
---

## Overview

KuralBot is a modern digital library for Thirukkural—calm, airy, and deeply readable. Built for Android following Material 3 Expressive principles, it pairs a soft mint-tinted top atmosphere fading into crisp off-white surfaces (`#F7F8F9`), pure white generously rounded cards (`#FFFFFF`), deep ink typography (`#111315`), and fresh emerald-mint accents (`#3CD19E` / `#1B8A63`).

The experience serves both daily readers seeking a single reflective couplet and students exploring all 1,330 Kurals across அறத்துப்பால், பொருட்பால், and காமத்துப்பால்.

### Do's and Don'ts

- **Do** prioritize Tamil text legibility with generous line heights, clear two-line couplet breaks, and crisp ink (`#111315`) on pure white (`#FFFFFF`) or soft off-white (`#F7F8F9`) surfaces.
- **Do** use generous rounded corners (`24px` cards, `9999px` floating pill navigation dock and action buttons) and airy spacing.
- **Do** keep touch targets at least `48px` tall on Android mobile (`393 × 852 dp`).
- **Don't** use glassmorphism (`backdrop-blur`), heavy drop shadows, or decorative clutter.
- **Don't** add login screens, user profiles, payment flows, or administrative dashboards.

## Colors

The palette pairs a crisp off-white canvas (`#F7F8F9`) and soft mint header wash (`#D7F7EB`) with pure white cards (`#FFFFFF`), deep ink primary controls (`#111315`), and fresh emerald-mint accents (`#3CD19E` for floating action buttons and active dots; `#1B8A63` for accessible text highlights).

- **Primary (`#111315`):** Deep ink used for primary action pills, active navigation icons, and key headings.
- **Secondary (`#1B8A63`):** Accessible emerald green used for chapter metadata, Kural number highlights, and interactive text links.
- **Accent Mint (`#3CD19E` / `#D7F7EB`):** Fresh mint used for the floating Random Kural FAB, active navigation dot, and soft top atmosphere wash.
- **Surface & Background (`#FFFFFF` / `#F7F8F9`):** Crisp off-white canvas with pure white rounded cards.

```yaml
colors:
  mint-glow: "#C8F5E3"
  mint-wash: "#E8FBF3"
  accent-mint: "#3CD19E"
  on-accent-mint: "#08291D"
  divider: "#EAECEF"
  highlight: "#E6FAF2"
  light:
    primary: "#111315"
    on-primary: "#FFFFFF"
    primary-container: "#E6FAF2"
    on-primary-container: "#0E523A"
    secondary: "#137352"
    on-secondary: "#FFFFFF"
    secondary-container: "#D7F7EB"
    on-secondary-container: "#0E523A"
    tertiary: "#3CD19E"
    on-tertiary: "#08291D"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F7F8F9"
    on-background: "#111315"
    surface: "#FFFFFF"
    surface-container-low: "#F7F8F9"
    surface-container: "#EFF3F4"
    surface-container-high: "#E5EAEB"
    on-surface: "#111315"
    on-surface-variant: "#6B727A"
    outline: "#8E959C"
    outline-variant: "#EAECEF"
  dark:
    primary: "#4DD4A4"
    on-primary: "#08291D"
    primary-container: "#163D30"
    on-primary-container: "#C8F5E3"
    secondary: "#7BE4BE"
    on-secondary: "#08291D"
    secondary-container: "#1B4D3D"
    on-secondary-container: "#D7F7EB"
    tertiary: "#4DD4A4"
    on-tertiary: "#08291D"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#0E1113"
    on-background: "#F0F4F5"
    surface: "#181C1F"
    surface-container-low: "#121618"
    surface-container: "#22282C"
    surface-container-high: "#2C3338"
    on-surface: "#F0F4F5"
    on-surface-variant: "#A8B0B7"
    outline: "#7D858C"
    outline-variant: "#2A3035"
```

## Typography

**Plus Jakarta Sans** provides the clean geometric-humanist look for English headings, UI labels, translations, and tabular numbers, paired with **Noto Sans Tamil** for crisp, highly readable Tamil couplets, chapter names, and meanings.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.3px
  tamil-kural:
    fontFamily: "Noto Sans Tamil"
    fontSize: 21px
    fontWeight: 600
    lineHeight: 35px
    letterSpacing: 0px
  tamil-kural-sm:
    fontFamily: "Noto Sans Tamil"
    fontSize: 17px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  tamil-title:
    fontFamily: "Noto Sans Tamil"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  tamil-body:
    fontFamily: "Noto Sans Tamil"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 26px
    letterSpacing: 0px
  tamil-label:
    fontFamily: "Noto Sans Tamil"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 26px
    letterSpacing: 0px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
```

## Layout & Spacing

Designed for Android mobile (`393 × 852 dp` reference viewport) using a single-column fluid grid with `20px` horizontal page margins and a `4px`/`8px` spatial rhythm. Respect Android status bar (`44px` top safe area) and floating pill bottom navigation dock across all root destinations.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy is expressed through **tonal surface shifts** (`#FFFFFF` cards on `#F7F8F9` off-white ground), a subtle soft mint top header wash, and **crisp 1px dividers** (`#EAECEF` in light mode, `#2A3035` in dark mode). The floating pill bottom navigation bar uses a soft, diffused shadow to float cleanly above scrolled content.

## Shapes

Material 3 Expressive rounded geometry gives every card, pill button, and floating dock an approachable, modern softness.

```yaml
rounded:
  sm: 12px
  DEFAULT: 16px
  md: 20px
  lg: 24px
  xl: 28px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are calm, deliberate, and restrained—never flashy. Interactive taps respond immediately, while bottom sheets (Random Kural, Share Preview) glide upward with standard Material 3 decelerating easing.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Calm, respectful, literary, and clear. Never colloquial or cluttered with marketing jargon.
- **Bilingual balance:** Tamil couplets and chapter names lead with prominence; English translations, explanations, and navigation labels support discovery cleanly.
- **Numbers:** Kural numbers appear as `குறள் 1` or `#1` in `tabular-nums`.
- **Empty & error states:** Reassuring, concise, and actionable (e.g., a gentle prompt to explore Kurals when bookmarks are empty, or a clear Retry action if loading fails).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **List** → `@components/list.html` — `list-single`, `list-two-line`, `list-leading-icon`, `list-trailing-action`, `list-interactive`, `list-interactive-2`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
