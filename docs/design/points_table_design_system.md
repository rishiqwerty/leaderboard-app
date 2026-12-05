---
name: "Points Table — Varsity Cobalt"
description: "Minimalist, crisp mobile-first design system for football league standings, live score entry, and knockout brackets."
---

## Overview

**Points Table** is a minimalist, high-clarity sports utility built for friends running weekend pickup cups and students organizing campus football tournaments. The interface trades noisy stadium graphics and dark betting-style clutter for an architectural, paper-clean aesthetic: cool mist surfaces, crisp 1px borders, athletic cobalt for primary actions, and lime-mint for live match states and promotion zones.

Every screen prioritizes fast pitch-side scanning and one-handed operation—tabular monospace numbers keep standings and scores aligned at a glance, while generous whitespace keeps focus on the match or table in front of you.

## Colors

The palette pairs a cool mist neutral ground with an athletic cobalt primary and a bright emerald-mint secondary for live indicators, wins, and qualification zones. Light mode is the primary experience for outdoor pitch-side legibility, with full dark mode support.

- **Primary:** Athletic cobalt for primary CTAs, active navigation tabs, and key interactive controls.
- **Secondary:** Pitch mint for live match badges, win indicators, and top-of-table qualification markers.
- **Tertiary:** Warm signal amber-terracotta for draws, warnings, or playoff cutoff lines.
- **Error:** Clear crimson for losses, red cards, or destructive actions.

```yaml
colors:
  light:
    primary: "#0037B0"
    on-primary: "#FFFFFF"
    primary-container: "#1D4ED8"
    on-primary-container: "#CAD3FF"
    secondary: "#006C4A"
    on-secondary: "#FFFFFF"
    secondary-container: "#82F5C1"
    on-secondary-container: "#00714E"
    tertiary: "#7F2500"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#A73400"
    on-tertiary-container: "#FFC9B7"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F7F9FC"
    on-background: "#191C1E"
    surface: "#F7F9FC"
    surface-dim: "#D8DADD"
    surface-bright: "#F7F9FC"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F2F4F7"
    surface-container: "#ECEEF1"
    surface-container-high: "#E6E8EB"
    surface-container-highest: "#E0E3E6"
    on-surface: "#191C1E"
    surface-variant: "#E0E1F4"
    on-surface-variant: "#434655"
    outline: "#747686"
    outline-variant: "#C4C5D7"
    inverse-surface: "#2D3133"
    inverse-on-surface: "#EFF1F4"
    inverse-primary: "#B7C4FF"
  dark:
    primary: "#B7C4FF"
    on-primary: "#002682"
    primary-container: "#1D4ED8"
    on-primary-container: "#CAD3FF"
    secondary: "#68DBA9"
    on-secondary: "#003825"
    secondary-container: "#25A475"
    on-secondary-container: "#002114"
    tertiary: "#FFB59C"
    on-tertiary: "#5C1900"
    tertiary-container: "#A73400"
    on-tertiary-container: "#FFC9B7"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#101416"
    on-background: "#E0E3E6"
    surface: "#101416"
    surface-dim: "#101416"
    surface-bright: "#363A3C"
    surface-container-lowest: "#0B0F11"
    surface-container-low: "#191C1E"
    surface-container: "#1D2022"
    surface-container-high: "#272A2D"
    surface-container-highest: "#323538"
    on-surface: "#E0E3E6"
    surface-variant: "#434655"
    on-surface-variant: "#C4C5D7"
    outline: "#8E90A0"
    outline-variant: "#434655"
    inverse-surface: "#E0E3E6"
    inverse-on-surface: "#2D3133"
    inverse-primary: "#2151DA"
```

## Typography

A three-role geometric system balances approachable readability with scoreboard precision. **Plus Jakarta Sans** anchors screen titles and tournament headers; **Inter** handles team names, metadata, and navigation; **JetBrains Mono** renders all match scores, goal differences, and points with `tabular-nums` alignment.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 46px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 30px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: -0.1px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.4px
  score-lg:
    fontFamily: "JetBrains Mono"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.5px
  score-lg-mobile:
    fontFamily: "JetBrains Mono"
    fontSize: 30px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.5px
  mono-md:
    fontFamily: "JetBrains Mono"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first **Fluid Grid** at 390px viewport width with 16px horizontal page margins and a strict 4px/8px spacing rhythm. Primary destinations share a fixed 64px bottom navigation bar with safe bottom padding (`pb-20` on `<main>`).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

**Crisp Glassmorphism:** Surfaces combine clean tonal layers (`surface` -> `surface-container-lowest` `#FFFFFF`) with frosted translucent glass (`backdrop-blur-md` and 80–90% opacity) on sticky headers, bottom navigation, and primary interactive buttons. Buttons use subtle inner highlights, soft ambient elevation, and tactile press states suited for Flutter's `BackdropFilter` and `InkWell` patterns.

## Shapes

Clean, restrained geometry: 12px (`md`) for cards, tables, and bracket match nodes; 8px (`DEFAULT`) for buttons, score steppers, and inputs; and full pill (`9999px`) for filter chips, status badges, and bottom nav active indicators.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  full: 9999px
```

## Motion & Micro-interaction

Snappy, mechanical scoreboard feedback. Tapping `+` or `-` on a score stepper responds in 100ms; switching rounds or tabs transitions opacity cleanly in 180ms. Respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 120ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Direct, crisp, and practical—written like a sharp matchday official. No marketing fluff.
- **Capitalisation:** Sentence case for headings, buttons, and labels; uppercase only for compact 2-letter table column headers (`MP`, `W`, `D`, `L`, `GD`, `PTS`) and match status tags (`LIVE`, `FT`).
- **Terminology:** Use "Points Table", "Matches", "Bracket", "Goal Diff", and "Matchday". Avoid jargon like "Analytics" or "Fixtures Hub".
- **Action labels:** Verb-led and concise (`Save Result`, `Start Match`, `Add Team`).
- **Numbers:** Always use `tabular-nums` for scores, standings, and timestamps (`19:30`, `+6`, `2–1`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Table** → `@components/table.html` — `table-standard`, `table-interactive`, `table-selectable`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
