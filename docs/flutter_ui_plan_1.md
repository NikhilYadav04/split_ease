# SplitEase — Flutter UI Design Plan

---

## Design System (from Mockup Analysis)

### Color Palette

```dart
class SplitEaseColors {
  // Core
  static const background  = Color(0xFFEEEEF6); // lavender-white bg
  static const surface     = Color(0xFFFFFFFF); // card white
  static const primary     = Color(0xFF3D35D4); // deep indigo
  static const primaryDark = Color(0xFF2E28A8); // pressed state

  // Text
  static const textPrimary   = Color(0xFF111827); // near-black
  static const textSecondary = Color(0xFF6B7280); // gray
  static const textAccent    = Color(0xFF3D35D4); // purple links

  // Status
  static const online  = Color(0xFF22C55E); // green dot
  static const positive = Color(0xFF16A34A); // amount owed to you
  static const negative = Color(0xFFDC2626); // amount you owe

  // Category badge fills (light tint)
  static const badgeTravel    = Color(0xFFEDE9FE); // light violet
  static const badgeHousehold = Color(0xFFFFF7ED); // light orange
  static const badgeSocial    = Color(0xFFDCFCE7); // light green
  static const badgeFood      = Color(0xFFFEF3C7); // light yellow
}
```

### Typography — `Inter` font

```dart
class SplitEaseText {
  // Usage: SplitEaseText.display(sw)  → big titles
  static TextStyle display(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: isTablet ? sw * 0.065 : sw * 0.075,
    fontWeight: FontWeight.w800,
    color: SplitEaseColors.textPrimary,
  );

  static TextStyle heading(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: isTablet ? sw * 0.045 : sw * 0.055,
    fontWeight: FontWeight.w700,
    color: SplitEaseColors.textPrimary,
  );

  static TextStyle label(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: isTablet ? sw * 0.022 : sw * 0.028,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: SplitEaseColors.textSecondary,
  );

  static TextStyle body(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: isTablet ? sw * 0.030 : sw * 0.038,
    fontWeight: FontWeight.w400,
    color: SplitEaseColors.textSecondary,
  );

  static TextStyle amount(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: isTablet ? sw * 0.060 : sw * 0.070,
    fontWeight: FontWeight.w800,
    color: SplitEaseColors.textPrimary,
  );
}
```

### Shared Widget Rules

| Component | Spec |
|---|---|
| **Card** | `borderRadius: 16`, `elevation: 0`, white bg, `BoxShadow(blurRadius:8, color: black.08)` |
| **Primary Button** | Full width, height `sh * 0.068`, radius 14, `primary` fill, white bold text |
| **TextField** | Outlined style, radius 10, `surface` fill, icon prefix, 1px `greyLight` border, 2px `primary` focused |
| **Bottom Nav** | 4 icons: Groups / Friends / Activity / Account, active item = purple pill container |
| **FAB** | `primary` color, `+` icon, `borderRadius: 18`, fixed bottom-right |
| **Category Badge** | `BorderRadius: 20`, small padding, tint bg + bold colored label text |
| **Avatar** | Circular, 44px phone / 56px tablet, overlapping stack with +N overflow label |
| **Online Dot** | 10px green circle, `Positioned` bottom-right of avatar |

---

## Responsive Sizing Rule

```dart
final double sw = MediaQuery.of(context).size.width;
final double sh = MediaQuery.of(context).size.height;
final bool isTablet = sw > 600;

// Padding
EdgeInsets.symmetric(
  horizontal: isTablet ? sw * 0.06 : sw * 0.05,
  vertical: sh * 0.02,
)

// Spacing between sections: SizedBox(height: sh * 0.03)
// Spacing between form fields: SizedBox(height: sh * 0.02)
```

---

## Screen 1 — Login

### ✅ Include
- App logo icon + "SplitEase" wordmark + tagline ("Shared expenses, simplified.")
- White card containing the full form
- `EMAIL ADDRESS` label (uppercase, tracking) + email field with mail icon
- `PASSWORD` label + password field with lock icon + eye toggle + `Forgot?` link (right-aligned)
- `Sign In →` full-width primary button
- `OR CONTINUE WITH` divider row
- Google + Apple social buttons (white, bordered, side by side)
- `Don't have an account? Create account` footer link

### ❌ Exclude
- Footer copyright text (too small, low value)
- Privacy / Terms links in footer

### Layout Notes
- Background `SplitEaseColors.background`, no Scaffold AppBar
- Logo top section: `sh * 0.15` from top (Center column)  
- Card: `Padding(sw * 0.05)`, full width minus `sw * 0.05` each side
- Logo icon: `Container(width: sw*0.18, height: sw*0.18)` with rounded square + primary bg
- Social buttons: `Row` with `Expanded` each, gap `sw * 0.03`

---

## Screen 2 — Register

### ✅ Include
- Top AppBar: logo left, `Sign In` text button right (no elevation)
- White card with `Create Account` heading + subtitle
- `FULL NAME` field (person icon)
- `EMAIL ADDRESS` field (mail icon)
- `PASSWORD` field (lock icon + eye toggle)
- Terms checkbox → `I agree to Terms of Service and Privacy Policy` (links in purple)
- `Create Account` full-width primary button
- `Or continue with` + Google/Apple buttons
- `Already have an account? Sign In` link at bottom

### ❌ Exclude
- Footer links (ABOUT / SUPPORT / LEGAL) — not needed in app
- Copyright row

### Layout Notes
- AppBar: transparent, `SplitEaseLogo` widget left, `TextButton("Sign In")` right
- Same card style as Login
- Terms row: `Row(crossAxisAlignment: start)` with `Checkbox` + `RichText`

---

## Screen 3 — Home

### ✅ Include
- Top bar: hamburger `IconButton` left, `SplitEase` logo center, circular avatar right
- Bold greeting `Hello, {name}` + owed-amount subtitle in purple
- **Summary cards** (3 stat cards, horizontal scroll or column):
  - TOTAL SPENT + `+12% this month` chip
  - ACTIVE ROOMS + `Across N categories`
  - PENDING DUES + `Settle now →` link  
- `Active Rooms` section header + `View All` link
- Room cards (see detail below)
- FAB `+` fixed bottom-right
- Bottom nav bar (Groups / Friends / Activity / Account)

### ❌ Exclude
- Search icon in top bar (save for Room Detail screen)
- "Across N categories" if category count not returned by API (use member count instead)

### Room Card ✅ Include
- Room name (bold) + category badge (top-right pill)
- `Updated Xh ago` subtitle
- Overlapping avatar stack + `N members` count
- Two stat boxes: `TOTAL EXPENSES` + `TRANSACTIONS N items`

### Room Card ❌ Exclude
- Room icon/image (not in backend model)

### Layout Notes
- Summary cards: `Column` of white cards (not horizontal scroll — cleaner on small phones)
- Room cards: `ListView.builder` with `shrinkWrap` inside `SingleChildScrollView`
- Avatar stack: `Stack` with negative left margin `sw * -0.025` per avatar

---

## Screen 4 — Create Room

### ✅ Include
- Top bar: hamburger, SplitEase, avatar (same as Home)
- Page title `Create Room` + subtitle
- **Generated Room Code card**: large bold code (`XJ9-K2L`), `GENERATED ID` label, copy icon button
- `ROOM NAME` underline text field
- `DESCRIPTION (OPTIONAL)` underline text area (3 lines)
- `This is a Trip` toggle row: icon + label + subtitle + `Switch`

### ❌ Exclude
- **Base Currency row** — not in backend model (Prisma schema has no currency field), skip for MVP
- Bottom nav omitted here (full-screen form pattern) — actually keep it (mockup shows it), include bottom nav

### Layout Notes
- Room Code card: `Container` with `surface` bg, radius 16, `Padding(sw*0.05)`, code text uses `SplitEaseText.amount` style in `primary` color
- Toggle row: `Row` → `Icon` + `Column(title,subtitle)` + `Spacer()` + `Switch`
- Fields: `TextField` with `underline` `InputDecoration` (no box border — matches mockup)
- `Create Room →` button stuck to bottom via `Column + Spacer` or `Align(bottomCenter)`

---

## Screen 5 — Room Detail

### ✅ Include
- Top AppBar: back arrow, `SplitEase` title, search icon, user avatar with initials
- `CURRENT ROOM` label (uppercase tracking)
- Room name (display font) + description subtitle
- `TRAVELERS` header + `N Members` count (right)
- Horizontal scrollable avatar row with online green dot
  - First avatar (You): purple ring border
  - Each avatar: name below, online dot overlaid
- `EXPENSES` header + `RECENT` filter chip (right)
- Expense list cards (see below)
- FAB `+` (add expense)
- `VIEW ALL TRANSACTIONS` text button at bottom
- Bottom nav

### ❌ Exclude
- Search functionality wiring for MVP (icon present, tap does nothing yet)
- Expense filter modal behind "RECENT" chip (show static label only for MVP)

### Expense Card ✅ Include
- Left: colored icon container (purple/orange/green based on category) with category icon
- Center: expense name (bold) + `Paid by {name}` subtitle
- Right: amount (bold) + category label below in color-matched text

### Layout Notes
- Avatar row: `SizedBox(height: sh*0.12)` + `ListView.builder(scrollDirection: Axis.horizontal)`
- Avatar width: `sw * 0.18`, spacing: `sw * 0.04`
- Online dot: `Positioned(bottom:2, right:2)` — `Container(width:10, height:10, color:online, shape:circle)`, border-white 2px
- First avatar purple border: `Container(decoration: BoxDecoration(border: Border.all(color:primary, width:2.5), shape:BoxShape.circle))`
- Expense card: white card, `Row`, left icon container `sw*0.12 × sw*0.12`, radius 12

---

## Shared Components to Build First

Before any screen, create these shared widgets:

| Widget | File |
|---|---|
| `SplitEaseLogo` | `shared/widgets/logo.dart` |
| `SETextField` | `shared/widgets/text_field.dart` |
| `SEPrimaryButton` | `shared/widgets/primary_button.dart` |
| `SESummaryCard` | `shared/widgets/summary_card.dart` |
| `SEBottomNav` | `shared/widgets/bottom_nav.dart` |
| `SEAvatarStack` | `shared/widgets/avatar_stack.dart` |
| `SECategoryBadge` | `shared/widgets/category_badge.dart` |
| `SEExpenseCard` | `shared/widgets/expense_card.dart` |
| `SERoomCard` | `shared/widgets/room_card.dart` |
