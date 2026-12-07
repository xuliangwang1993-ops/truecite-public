# TrueCite — Flutter UI rebuild

A Flutter (web-first, responsive) rebuild of the public TrueCite site
(<https://truecite.com.au>) with a more refined UI. All copy is taken from the
live site as served on 7 December 2026; nothing here adds features or claims
the service does not make. Account, registration, payment and developer pages
stay on truecite.com.au and are linked, not re-implemented.

## Run

```bash
cd truecite_flutter
flutter pub get
flutter run -d chrome
```

Build: `flutter build web --release` (output in `build/web`). CI does this on
GitHub runners — see `.github/workflows/flutter-web.yml`.

### Live Try page

The Try screen calls the same guest endpoints as the live page
(`GET /api/jurisdictions`, `POST /api/try`). By default it targets
`https://truecite.com.au`; when served from truecite.com.au itself it calls
same-origin. Override with:

```bash
flutter run -d chrome --dart-define=TRUECITE_API_BASE=http://localhost:8080
```

Served from another origin (e.g. `flutter run` on localhost), the browser will
block the call unless the service sends CORS headers for that origin; the
screen then shows a clear "could not be reached" state with a link to the
live Try page. Each live run is logged by the service as a demonstration run.

## Screens

| Route       | Screen        | Content |
|-------------|---------------|---------|
| `/`         | Home          | Hero, scope card, three outcomes, 01/02/03 pillars, "Your data", how it sits in a firm, shield & sword, evidence, why this exists, method steps, pricing teaser, membership |
| `/try`      | Try a citation| Citation / case name / jurisdiction form, live check with animated result card, details panel, copy request hash |
| `/method`   | Method        | Safe / Effective statement, outcome table, method steps, courts' requirements, attribution |
| `/pricing`  | Pricing       | Promotion banner, trial, plans, developer API tiers, credit FAQ |
| `/security` | Data security | Short version, what we receive by product, what we never receive, the honest limit |

## Design system

- **Palette** — the live site's own tokens (`lib/theme/tokens.dart`): ink
  `#14213D` on paper `#ECE7DB`, surfaces `#F6F2E8` / `#E3DCCB`, gilt `#9E8445`
  reserved for the interpunct and accents, outcome tones pass `#2F5D4B`, fail
  `#7A1F2B`, pending `#9A7420`. Full dark theme from the site's dark tokens,
  following the system setting.
- **Type** — Libre Caslon Display (headlines), Libre Caslon Text (reading),
  Courier Prime (labels, citations, evidence), via `google_fonts`.
- **Spacing** — 4-pt scale (`Space`), 1120 px content width, 680 px prose
  measure, breakpoints at 720 / 1024 px.
- **Motion** — restrained: staggered fade-and-rise on entry
  (`flutter_animate`), fade/slide route transitions, hover lift on cards,
  animated nav underline, sticky blurred header that firms up on scroll,
  animated result card and FAQ. All entrance motion is skipped when the OS
  asks for reduced motion.

## Structure

```
lib/
  main.dart               MaterialApp.router, light + dark themes
  app/router.dart         go_router routes with fade transitions
  theme/                  tokens (colours, spacing, motion) and ThemeData
  content/copy.dart       all page copy, verbatim from the live site
  services/               API client + port of try-outcome.mjs
  widgets/                scaffold (header, drawer, footer), cards, reveal
  screens/                home, try, method, pricing, security
```
