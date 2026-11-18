---
name: KEBAB
description: "The student journal: readable, attributed club discussion in white and cobalt."
colors:
  primary: "#244FC4"
  ink: "#1C2D50"
  background: "#F5F7FC"
  surface: "#FFFFFF"
  primary-container: "#E9EFFC"
  dark-primary: "#B2C5FF"
  dark-background: "#101624"
  dark-surface: "#141B2B"
  dark-on-surface: "#E4E9F5"
  dark-primary-container: "#233967"
  dark-on-primary-container: "#DCE5FF"
typography:
  headline-large:
    fontSize: "32px"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "0px"
  headline-medium:
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
    letterSpacing: "0px"
  title-large:
    fontSize: "22px"
    fontWeight: 600
    lineHeight: 1.27
    letterSpacing: "0px"
  title-medium:
    fontSize: "16px"
    fontWeight: 500
    lineHeight: 1.5
    letterSpacing: "0.15px"
  body-large:
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.6
    letterSpacing: "0.5px"
  body-medium:
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0.25px"
  body-small:
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
    letterSpacing: "0.4px"
  label-large:
    fontSize: "14px"
    fontWeight: 500
    lineHeight: 1.43
    letterSpacing: "0.1px"
rounded:
  control: "12px"
spacing:
  gap-8: "8px"
  gap-12: "12px"
  gap-16: "16px"
  inset-20: "20px"
  page-padding: "24px"
  section-28: "28px"
  section-40: "40px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    typography: "{typography.label-large}"
    rounded: "{rounded.control}"
    padding: "14px 20px"
  button-tonal:
    typography: "{typography.label-large}"
    rounded: "{rounded.control}"
    padding: "14px 20px"
  button-outlined:
    textColor: "{colors.primary}"
    typography: "{typography.label-large}"
    rounded: "{rounded.control}"
  button-text:
    textColor: "{colors.primary}"
    typography: "{typography.label-large}"
  input:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.control}"
    padding: "16px"
  chip:
    typography: "{typography.label-large}"
    rounded: "{rounded.control}"
    padding: "8px"
  navigation-rail:
    backgroundColor: "{colors.primary-container}"
  reading-container:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.control}"
  discussion-row:
    padding: "20px"
  notice:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "16px"
---

# Design System: KEBAB

## Overview

**Creative North Star: "The student journal"**

A student journal translated into a familiar forum: topics lead, readable arguments follow, and every contribution belongs to a member. White reading surfaces, cobalt selection and actions, pale blue context areas, navy text, system UI typography and compact divided lists make discussion readable and participation straightforward.

The journal is expressed through reading hierarchy and attribution. Native controls provide familiar participation, profile and moderation actions; the interface does not simulate a physical notebook. Dark appearance preserves the same reading hierarchy with dark navy surfaces and a lighter action color.

**Key Characteristics:**
- White reading surfaces and cobalt actions.
- Readable system UI typography and compact divided lists.
- Bounded reading columns with wrapping attribution.
- Native controls and labeled argument stances.
- Light, dark and system-following appearance.

**Source authority.** `lib/core/app_theme.dart` owns shared theme and layout settings; `lib/widgets/common.dart` supplies shared patterns; `lib/features/` shows their actual application; `lib/main.dart` installs both themes. This is a source-based record, not a new platform certification. The approved visual language comes from `.impeccable/surfaces/lib-main-dart.md` and `PRODUCT.md`.

**Native units and portable tokens.** Frontmatter `px` values encode Flutter logical pixels, not device pixels or application CSS. Text sizes are unscaled Material text-theme values and remain subject to Flutter text scaling. The typography values combine the installed Flutter 3.44.8 Material 2021 English-like scale with the explicit app overrides described below. Frontmatter colors are explicit application constants only; component color assignments describe light appearance. Dark appearance uses the role mapping below. `.impeccable/design.json` extends these tokens with metadata and illustrative browser-panel translations; Dart is authoritative.

## Colors

White, cobalt, pale blue and navy distinguish action, context and reading without introducing a separate decorative accent palette.

### Primary

- **Cobalt** (`primary`): the seed and explicit light `ColorScheme.primary`; filled actions, category emphasis, active iOS tabs and supporting icons.
- **Pale blue context** (`primary-container`): the explicit light `primaryContainer`; introductory panel, extended navigation background and informational notices. `onPrimaryContainer` uses `ink` in light appearance.
- **Light cobalt** (`dark-primary`): the explicit dark primary action role.
- **Deep blue context** (`dark-primary-container`) with **light context ink** (`dark-on-primary-container`): dark counterparts of contextual surfaces and their foregrounds.

### Neutral

- **Navy ink** (`ink`): explicit light `onSurface` and `onPrimaryContainer`.
- **White reading surface** (`surface`): explicit light surface for the shared discussion container, filled inputs, app bar and Material bottom navigation.
- **Cool page ground** (`background`): the light scaffold background surrounding reading surfaces.
- **Night ground**, **night surface** and **light ink** (`dark-background`, `dark-surface`, `dark-on-surface`): explicit dark scaffold, surface and foreground roles.

### Generated Material roles

`ColorScheme.fromSeed(seedColor: AppStyle.primary, brightness: brightness)` generates the complete scheme before `copyWith` replaces **only** `primary`, `surface`, `onSurface`, `primaryContainer` and `onPrimaryContainer`. Scaffold background is a separate `ThemeData` override. `onPrimary`, `outline`, `outlineVariant`, `secondaryContainer`, `onSecondaryContainer`, tertiary, error and surface-container roles remain generated. They are not additional hand-authored brand colors or guaranteed aliases of the explicit palette.

Outlined fields and dividers use generated `outlineVariant`; tonal buttons and selected Material chips use generated secondary-container roles. Error notices use `errorContainer`/`onErrorContainer`. The preview disclosure uses `tertiaryContainer`/`onTertiaryContainer`. Keep these semantic roles rather than freezing their current generated values into new app constants. Native selection indicators and state layers also follow framework defaults.

**The Semantic Color Rule.** Apply colors through the active theme's roles so light and dark appearance retain their paired foregrounds and backgrounds.

## Typography

**Display and body family:** Flutter's platform-resolved UI typography. `AppStyle.fontFamily` is `null`; no custom family is installed by this theme. Flutter Material resolves Roboto on Android/Linux and Cupertino system typography on iOS. This is native framework typography, not a CSS `system-ui` declaration or a promise to use the user's Linux desktop font. Panel examples use `system-ui` only as a browser approximation.

**Character:** Clear system type carries the explicitly approved native student-journal direction. Stronger headings and comfortable argument leading establish hierarchy without an ornamental display face. No `displayLarge`, `displayMedium` or `displaySmall` style is used by the feature UI.

### Hierarchy

| Role | Application | Ownership |
| --- | --- | --- |
| `headline-large` | App name on authentication | Material size/leading; app sets weight to 700 |
| `headline-medium` | Page introductions, discussion titles and profile names | Material size/leading; app sets weight to 700 |
| `title-large` | Discussion-row titles, sections and empty-state titles | Material size/leading; app sets weight to 600 |
| `title-medium` | Report excerpts and moderation member names | Material default |
| `body-large` | Selectable arguments and profile biography | Material size/weight; app sets height to 1.6 |
| `body-medium` | Ordinary text, explanations and discussion excerpts | Material size/weight; app sets height to 1.5 |
| `body-small` | Dates, reply counts and supporting guidance | Material default |
| `label-large` | Category/author labels, buttons and chips | Material default |

Native text roles, rather than a fixed ratio or web heading scale, are the reusable hierarchy. App-bar titles, avatar labels and other controls retain the framework styles selected by their widgets. Inline `TextStyle` color changes inherit surrounding typography. The source does not clamp `MediaQuery` text scaling.

**The Reading Hierarchy Rule.** Use theme text roles for titles, arguments and metadata; retain the larger body role and selectable text for full arguments.

## Layout

- **Bounded single column:** `PageBody` aligns content at the top center and constrains its outer width to `AppStyle.contentWidth` (860 logical pixels), then applies `AppStyle.pagePadding` on every side. The usable inner width at that maximum is 812 logical pixels. Profile/edit/report bodies use 680; authentication uses 500. These limits include padding.
- **Adaptive navigation:** `AppShell` switches at `AppStyle.navigationBreakpoint` (840 logical pixels of shell width). At or above it, an extended rail uses a minimum width of 220; below it, bottom navigation is shown. There is no other application breakpoint.
- **Native containment:** scaffolds use `SafeArea`; forms and detail content scroll. Authentication is centered within its scrollable body. Forum content uses a refreshable list.
- **Rhythm:** repeated gaps and insets are recorded in frontmatter. Fields generally separate by `gap-16`; discussion rows use `inset-20`; page and introductory-panel insets use `page-padding`. Wider gaps separate sections rather than enlarging every row.
- **Compact reading:** the forum places multiple topics inside one clipped surface with dividers, not one raised card per topic. Row metadata uses `Wrap`; category filters scroll horizontally; reply stances and moderation action groups wrap. Full arguments grow vertically; only list previews are intentionally truncated.

## Elevation & Depth

The application defines no custom shadows. Surface contrast, pale contextual areas and thin dividers provide the reading hierarchy. The app bar's resting elevation is explicitly zero; discussion containers are flat `Material` surfaces. Material controls, menus, dialogs, ink responses and the app bar's scrolled-under state retain framework elevation and state behavior where not overridden. Zero resting elevation is not a prohibition on native feedback or overlays.

Motion is likewise delegated: `openPage` uses `CupertinoPageRoute` on iOS and `MaterialPageRoute` elsewhere; confirmations use `showAdaptiveDialog` and `AlertDialog.adaptive`. No app-authored duration/easing scale or reduced-motion override is present. Do not invent one in documentation.

**The Flat Reading Surface Rule.** Separate discussion rows with tonal surfaces and dividers; leave overlay depth and interaction feedback to the native framework.

## Shapes

The shared gently rounded control shape is `rounded.control`, sourced from `AppStyle.radius`. Filled and outlined buttons, outlined inputs, chips and notices use it; forum introduction and list containers currently repeat the same radius as local literals. The list container clips its ink responses with `Clip.antiAlias`. Dividers have thickness and occupied space of one logical pixel.

This radius is not universal: text buttons, navigation selection indicators, menus and adaptive dialogs retain framework shapes. Initials avatars remain circular (shell radius 18; profile radius 36; moderation defaults to `CircleAvatar`). No illustration, stock photograph or generated decorative raster appears in the UI. The launcher mark is authored in-repo: `tool/generate_icons.py` renders a white geometric K on the cobalt field for Android, iOS, and Linux. Provenance is recorded in `.impeccable/review/asset-provenance.md`; the iOS launch images remain template artwork.

## Components

### Buttons

**Familiar actions with restrained emphasis.**

- **Filled primary:** `FilledButton`/`.icon`, `primary` with generated `onPrimary`, shared rounded shape and frontmatter padding. Used for publishing, replying, account submission and saving.
- **Filled tonal:** `FilledButton.tonal`, generated `secondaryContainer`/`onSecondaryContainer`, with the same app-level shape and padding; used for reviewing reports.
- **Outlined:** `OutlinedButton`/`.icon`, primary foreground and framework outline, shared rounded shape; used for editing and secondary navigation. Padding is framework-owned.
- **Text:** `TextButton`/`.icon`, primary foreground with framework shape/padding; used for profile links, account switching, retry and secondary actions.
- **Sizing and states:** all three themed button classes set `minimumSize: Size(48, 48)`, not a fixed height or a universal measured touch-target guarantee. Framework density, layout and text scaling still apply. Hover, focus, press and disabled states remain native. Busy form actions disable their callbacks and use `BusyLabel`, a 20-logical-pixel progress indicator with stroke width 2.

### Inputs / Fields

**Labeled, filled and outlined.** `TextField`, `TextFormField` and dropdown form fields share a surface fill, rounded outline and `gap-16` content inset. The enabled outline uses generated `outlineVariant`; focus, hover, error, disabled borders and floating labels follow Material defaults. Validators provide text errors; submission errors use `Notice`. Multi-line arguments expand between configured minimum and maximum lines; all forms remain scrollable. Preserve labels, password visibility controls and autofill semantics instead of flattening them into decorative text.

### Chips

**Explicit topic and stance labels.** `ChoiceChip`, `FilterChip` and display `Chip` share the rounded shape, no explicit border, and `gap-8` component padding. This is chip padding, not its complete label inset or final height: native label padding and tap-target behavior still apply. Topic selection and “My discussions” use native selection states. Reply composition offers For, Against and Exploring; posted replies display their stance as a chip. There is no custom red/green stance palette. Hover/focus/disabled visuals and selected fills are framework-generated.

### Cards / Containers

**One shared reading surface.** The forum list uses a white/dark `surface` `Material` with the shared rounded shape and clipped edges. It has no extra list-wide padding; each row owns its inset. The introduction uses `primaryContainer`/`onPrimaryContainer` and page-sized padding. These are structural containers rather than a general elevated-card system.

### Navigation

**Native destinations matched to available width.** The wide extended `NavigationRail` sits on `primaryContainer`; its selection indicator and label states are Material defaults. Compact Android/Linux uses `NavigationBar` on `surface`. Compact iOS uses `CupertinoTabBar` with primary active color and generated `onSurfaceVariant` inactive color, plus Cupertino icons. Destinations are Forum, My profile and, for administrators, Moderation. An `IndexedStack` keeps destination pages mounted. App bars are left-aligned with surface/onSurface colors. Detail pages use platform-specific navigation routes and standard back affordances.

### Discussion Rows

**Topics first, attribution always present.** An `InkWell` covers the entire padded row. Category and actual Pinned/Closed status precede the title; a two-line ellipsized excerpt follows. Author, date and reply count wrap below. Titles use `title-large`; category and author use `label-large`; supporting metadata uses `body-small`. Category labels express real filtering information, not decorative eyebrows. Native ink feedback supplies hover/focus/press response. Dividers separate rows inside their shared surface.

### Notices and Empty States

**Explain the state and offer the next available action.** `Notice` fills available width, uses the shared radius and `gap-16` inset, and pairs either primary-container or error-container foreground/background roles. It can include an action below its message. `EmptyState` uses centered text, a primary-colored native icon (40 logical pixels), a `title-large` heading and optional action. `LoadView` renders native progress while loading, then content or an error notice with “Try again.” Transient feedback uses a standard `SnackBar`.

## Do's and Don'ts

### Do:
- **Do** use active theme roles and preserve their paired foregrounds in light and dark appearance.
- **Do** keep discussion titles, full arguments and attribution in the established text hierarchy.
- **Do** keep compact topics in a shared divided reading surface with wrapping metadata.
- **Do** retain native focus, selection, back navigation and text-scaling behavior.
- **Do** identify preview members and discussions as sample data.

### Don't:
- **Don't** present generated Material roles or browser-panel approximations as explicit application color overrides.
- **Don't** replace the approved system UI typography with a decorative display face.
- **Don't** turn functional category and stance labels into ornamental badges or invent a stance color code.
- **Don't** treat the shared radius as an instruction to replace native avatar, navigation or dialog geometry.
- **Don't** redraw the launcher K by hand in a different weight or color; regenerate it with `tool/generate_icons.py` so Android, iOS, and Linux stay identical.
