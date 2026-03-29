# SplitEase — Project Handoff Context for Claude

Hello! You are picking up the development of **SplitEase**, a real-time expense splitting application (similar to Splitwise but with trip analytics and real-time WebSockets). 

This document contains exactly where the project currently stands and what needs to be done next.

---

## 🏗️ Architecture & Stack
- **Backend:** Node.js, Express, Socket.IO, PostgreSQL (via Prisma). **(100% COMPLETE)**
- **Frontend:** Flutter.
- **State Management & Routing:** GetX (`get` package).
- **Networking:** Dio (`ApiClient` handles JWT auth and auto-refresh).

---

## ✅ What Has Been Completed (Do NOT rebuild these)

1. **Backend** is fully functional and running locally at `http://10.0.2.2:3000/api`.
2. **Flutter Project Scaffold** is fully set up in the `/mobile` directory.
3. **pubspec.yaml** is fully configured with all necessary packages (GetX, Dio, Google Fonts, FL Chart, etc.).
4. **Design System & Tokens** are implemented in `lib/core/constants/` (`colors.dart`, `text_styles.dart`).
5. **App Routing** is fully wired up in `lib/core/utils/app_routes.dart` and `main.dart`.
6. **All 13 Shared Widgets** have been built to pixel-perfection in `lib/shared/widgets/`.
7. **All 10 UI Screens are 100% Built (Static UI):**
   - `LoginScreen` & `RegisterScreen`
   - `HomeScreen` (Bottom Nav: Groups)
   - `CreateRoomScreen`
   - `RoomDetailScreen`
   - `AddExpenseScreen`
   - `BalanceScreen` (Bottom Nav: Friends)
   - `ActivityScreen` (Bottom Nav: Activity)
   - `AnalyticsScreen` (Donut & Bar Charts via `fl_chart`)
   - `ExportScreen` (PDF preview card)
   - *Note: All screens currently compile cleanly with zero errors.*

---

## 📐 The Golden Rule: Responsive Sizing
We are strictly using proportion-based sizing for true responsiveness across phones and tablets. **Do NOT use hardcoded heights, widths, or font sizes.**

Use this boilerplate at the top of every `build` method:
```dart
final double sw = MediaQuery.of(context).size.width;
final double sh = MediaQuery.of(context).size.height;
final bool isTablet = sw > 600;
```

**Sizing Rules:**
- **`sw` (Screen Width) drives EVERYTHING horizontal and proportional:** Font sizes, border radius, icon sizes, square dimensions, horizontal padding.
  - *Example:* `fontSize: sw * 0.04`, `borderRadius: sw * 0.03`, `Icon(size: sw * 0.05)`
- **`sh` (Screen Height) drives EVERYTHING vertical:** Heights of buttons/cards, vertical spacing (`SizedBox(height:)`), vertical padding.
  - *Example:* `height: sh * 0.068`, `SizedBox(height: sh * 0.02)`

---

## 🚀 Your Next Steps (API Integration)

Now that **all UI screens are built with static/dummy data**, your task is to **wire them up to the real Node.js backend using GetX Controllers.**

**Please proceed with the following steps:**

### Step 1: Services & Repositories
- Look at `ApiClient` (`lib/core/network/api_client.dart`).
- Create repository classes (e.g., `AuthRepository`, `RoomsRepository`, `ExpensesRepository`) to interface with the backend endpoints defined in the backend codebase (`backend/src/routes/`).

### Step 2: Controller Logic (GetX)
- Update the existing controller stubs in `lib/features/**/presentation/controllers/`:
  - `AuthController`: Map `login()` and `register()` to actual API calls. Handle JWT storage and `ApiClient` token setting.
  - `RoomsController`: Fetch real rooms for `HomeScreen`, handle `createRoom`, and fetch room details for `RoomDetailScreen`.
  - `ExpensesController`: Handle adding new expenses and calculating splits.
  - `BalancesController`: Fetch settlements and optimize balances.
  - `AnalyticsController`: Fetch analytics data and map it to `fl_chart` models.

### Step 3: UI Data Binding
- Replace the `const _dummyData` arrays inside the built screen widgets with `Obx()` reactive streams observing the controllers.
- Hook up the `onTap` and `onPressed` handlers of the UI components (like `SEPrimaryButton`) to trigger the controller methods.

**Remember:** 
- The UI is already built beautifully—focus solely on data binding, error states (show Snackbars), and loading states!
- The backend uses standard bearer token auth. After login, save the token using `flutter_secure_storage` and update the `ApiClient` interceptor.
