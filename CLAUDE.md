# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run the app
cd mobile && flutter run

# Hot reload is automatic in flutter run. Hot restart: press R in terminal.

# Analyze (lint)
cd mobile && flutter analyze

# Build APK
cd mobile && flutter build apk --release
```

No tests exist yet. The backend runs at `http://10.0.2.2:3000` (Android emulator localhost) — see `lib/core/constants/app_constants.dart`.

## Architecture

Feature-based structure under `lib/features/`. Each feature has:
```
features/<name>/
  data/           # API calls (not yet implemented — screens use mock data)
  domain/         # Models/use-cases
  presentation/
    bindings/     # GetX DI — lazy-puts the controller
    controllers/  # GetX controllers (Rx state)
    screens/      # UI screens
```

Routing and DI are centralized in `lib/core/utils/app_routes.dart`. Every route declares its binding there. To add a screen: create it, create a binding, register a `GetPage` in `AppRoutes.pages`.

Route parameters use `:id` pattern (e.g. `/room/:id`). Navigate with:
```dart
Get.toNamed(AppRoutes.roomDetail.replaceAll(':id', roomId), arguments: data);
// Read back:
Get.parameters['id']   // URL param
Get.arguments          // passed object
```

**Shared widgets** live in `lib/shared/widgets/` — use these before creating new ones:
`SEPrimaryButton`, `SERoomCard`, `SEExpenseCard`, `SECategoryChip`, `SEBottomNav`, `SEEmptyState`, `SEAvatarStack`, `SplitEaseLogo`, `SECategoryBadge`, `SEShimmerCard`, `SETextField`.

## Design System

**Colors** — `SEColors` in `lib/core/constants/colors.dart`. All colors must come from here. Key tokens:
- Backgrounds: `SEColors.background` → `surfaceDeep` → `surface` (darkest to lightest)
- Primary: `SEColors.primary` (#6C63FF violet), `SEColors.primaryLight`, gradients: `SEColors.primaryGradient`
- Accent: `SEColors.accent` (#E8FF57 lime) — used for FABs, CTAs, badges
- Text: `textPrimary` / `textSecondary` / `textMuted`
- Semantic: `SEColors.positive` (green), `SEColors.negative` (red), `SEColors.online` (green dot)

**Typography** — always specify `fontFamily` explicitly at the widget level. `ThemeData` in `main.dart` defaults to `Inter` but screens override it:
- **`'DM Sans'`** — all body copy, labels, UI text, captions
- **`'Playfair Display'`** — headings, amounts, editorial moments (italics welcome)

**Layout** — all sizing is responsive via `sw` (screen width) and `sh` (screen height) from `MediaQuery`. Tablet breakpoint: `sw > 600`.

**Background texture** — all main screens use `_DotGridPainter` (subtle violet dot grid) via `Stack > Positioned.fill > CustomPaint`. New screens should follow this pattern.

**FAB convention** — use accent (lime) `SEColors.accent` with `SEColors.textDark` icon, rounded rectangle shape, lime shadow. Not a gradient.

**Cards/containers** — use `SEColors.surfaceDeep` + `Border.all(color: SEColors.inputBorder)` for input/content cards. Use `SEColors.primaryGradient` only for hero/featured cards.

## State Management

GetX reactive state: use `RxType` + `.obs` in controllers, `Obx(() => ...)` in widgets. `Get.find<Controller>()` to access. Controllers are scoped to routes via bindings — they're disposed when the route is popped.

## Network / Auth

`ApiClient` (singleton) auto-injects Bearer token and handles 401 refresh. Tokens stored in `FlutterSecureStorage` under keys `AppConstants.tokenKey` / `AppConstants.refreshKey`. All screens currently use **mock data** — API integration is the next phase.
