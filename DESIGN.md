# Emoji Battery New Styles Design System

## Identity
- **Product:** Emoji Battery New Styles — Playful Emoji Battery & Status Bar Studio
- **Aesthetic:** Tactile Clay Minimal — warm cream surfaces, deep studio teal, and terracotta coral accents (zero generic AI purple/blue gradients).
- **Platform:** Material Design 3 (Android phones & tablets with adaptive `NavigationBar` / `NavigationRail`).

## Color Tokens

### Light Theme
| Token | Hex | Role |
|---|---|---|
| `lightBg` | `#FAF7F2` | Scaffold background (Alabaster Cream) |
| `lightSurface` | `#FFFFFF` | Cards, navigation bar, sheets |
| `lightSurfaceVariant` | `#F2ECE1` | Tonal icon boxes & muted containers |
| `lightPrimary` | `#C84427` | Primary buttons & focus CTA (AA+ on white) |
| `lightPrimaryBright` | `#E85D3F` | Graphic accents & battery fills |
| `lightSecondary` | `#0E7C7B` | Active nav, switches, sliders, language selection |
| `lightAmber` | `#D97706` | Pro badge & warm highlight accent |
| `lightInk` | `#1A1715` | Primary ink text (>16:1 contrast) |
| `lightMuted` | `#5F5850` | Secondary body & caption text (>6.5:1 contrast) |
| `lightOutline` | `#E4DDD2` | Crisp 1px borders & dividers |

### Dark Theme
| Token | Hex | Role |
|---|---|---|
| `darkBg` | `#121417` | Deep Graphite scaffold |
| `darkSurface` | `#1B1E23` | Cards & sheets |
| `darkSurfaceVariant` | `#252A31` | Elevated tonal boxes |
| `darkPrimary` | `#FF8364` | Coral CTA accent (dark `#2B0B03` foreground) |
| `darkSecondary` | `#4FD1CE` | Active controls & teal highlight |
| `darkInk` | `#F5F2EC` | Primary light text |
| `darkMuted` | `#B5AFA6` | Secondary text |
| `darkOutline` | `#2E343D` | Subtle dark borders |

## Typography & Layout
- Material 3 type scale (`displaySmall` 30sp w800 → `bodySmall` 12sp w500) with tabular figures for live battery percentages and clocks.
- Minimum touch target: **48×48 dp** on all interactive controls.
- Spacing rhythm: **4 / 8 / 12 / 16 / 20 / 24 / 32 dp**.
- Icon discipline: Material Rounded vector icons for all structural UI; emojis and sticker WebPs appear solely as user customization content.
- Reduced motion respected via `MediaQuery.disableAnimationsOf(context)`.
