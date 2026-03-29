# SplitEase Portfolio Feature Plan

## Context
Adding 6 features to make the SplitEase Flutter app portfolio-ready: Settle Up confirmation, Edit Expense, Member Join notification with sound, QR Code invite, Pending stat on Home, and Expense Search.

---

## Feature 1 — Settle Up Confirmation Dialog
**Files:** `balance_screen.dart`

**Current state:** `onMarkSettled: () => _ctrl.markSettled(s)` calls the API immediately with no confirmation.

**Change:** Add `_confirmSettle(SettlementModel s)` in `_BalanceScreenState` that shows an `AlertDialog` (same style as delete dialog in `expense_detail_screen.dart`) with:
- Title: "Confirm Settlement"
- Body: "Mark ₹{amount} from {fromName} → {toName} as settled?"
- Cancel / Settle buttons
- On confirm → `_ctrl.markSettled(s)`

Replace `onMarkSettled: () => _ctrl.markSettled(s)` → `onMarkSettled: () => _confirmSettle(s)`

No controller change needed — `markSettled()` already does the API call + optimistic state.

---

## Feature 2 — Edit Expense (full CRUD)
**Files:** `expenses_remote_datasource.dart`, `expenses_repository_impl.dart`, `expenses_controller.dart`, `add_expense_screen.dart`

**Current state:** Edit button navigates to `add_expense_screen` with `editMode: true` and prefills fields. `_submit()` always calls `addExpense()` regardless of edit mode.

**Changes:**

1. **`expenses_remote_datasource.dart`** — add `updateExpense()`:
   ```dart
   Future<ExpenseModel> updateExpense({
     required String roomId, required String expenseId,
     required String name, required String category,
     required double amount, required String paidById,
     required String splitType,
     required List<Map<String, dynamic>> participants,
   }) async {
     final data = await _client.put(
       '/rooms/$roomId/expenses/$expenseId',
       data: { name, category, amount, paidById, splitType, participants },
     );
     return ExpenseModel.fromJson(data['data']);
   }
   ```

2. **`expenses_repository_impl.dart`** — forward to datasource (same signature).

3. **`expenses_controller.dart`** — add `updateExpense()` that calls repo, then `RoomsController.fetchExpenses(roomId)`, then `Get.back()` twice (close detail + add screen).

4. **`add_expense_screen.dart`** — in `_submit()`:
   - If `_editMode`, extract `expense.id` from `Get.arguments['expense']` and call `ExpensesController.updateExpense(...)`.
   - Otherwise call `addExpense(...)` as today.

---

## Feature 3 — Member Joined Snackbar + Sound
**Files:** `pubspec.yaml`, `rooms_controller.dart`, new asset `assets/sounds/join_chime.mp3`

**Changes:**

1. **`pubspec.yaml`** — add `audioplayers: ^6.0.0` under dependencies; add `assets/sounds/` folder.

2. Add a short chime mp3 file to `mobile/assets/sounds/join_chime.mp3`.

3. **`rooms_controller.dart`** — update `room:member_joined` handler:
   ```dart
   SocketService.instance.on('room:member_joined', (data) async {
     final name = (data is Map ? data['name'] as String? : null) ?? 'Someone';
     fetchRoomDetail(roomId);
     // Play sound
     final player = AudioPlayer();
     await player.play(AssetSource('sounds/join_chime.mp3'));
     // Show snackbar
     Get.snackbar(
       '', '',
       titleText: Text('$name joined the room 👋', style: DM Sans bold),
       messageText: Text('A new member is here', style: DM Sans),
       backgroundColor: SEColors.surfaceDeep,
       colorText: SEColors.textPrimary,
       snackPosition: SnackPosition.TOP,
       duration: Duration(seconds: 3),
       margin: EdgeInsets.all(16),
       borderRadius: 14,
       icon: Icon(Icons.person_add_rounded, color: SEColors.accent),
     );
   });
   ```

---

## Feature 7 — QR Code Invite (bottom sheet)
**Files:** `pubspec.yaml`, `room_detail_screen.dart`

**Current state:** `RoomModel` has a `code` field (e.g. "ABCD12"). No invite UI.

**Changes:**

1. **`pubspec.yaml`** — add `qr_flutter: ^4.1.0`.

2. **`room_detail_screen.dart`** — in the `_HeroBanner` quick-action row, add a 4th `_HeroAction` button: icon `Icons.qr_code_rounded`, label "Invite", `onTap: () => _showInviteSheet(context, roomCode, sw, sh)`.

3. **`_showInviteSheet()`** (private function in `_RoomDetailScreenState`):
   - `showModalBottomSheet` with `SEColors.surfaceDeep` background, rounded top corners
   - Title: "Invite to Room"
   - `QrImageView(data: roomCode, size: 200, backgroundColor: white, foregroundColor: SEColors.primary)`
   - Room code text in large `Playfair Display`
   - Copy button: `Clipboard.setData(ClipboardData(text: roomCode))` → show `Get.snackbar('Copied!'...)`

---

## Feature 8 — Pending Stat on Home Screen
**Files:** `rooms_controller.dart`, `home_screen.dart`

**Current state:** `/user/stats` already exists and is used in `account_screen.dart`, returning `{ pendingCount, settledCount }`.

**Changes:**

1. **`rooms_controller.dart`** — add:
   ```dart
   final pendingCount = 0.obs;

   Future<void> fetchUserStats() async {
     try {
       final data = await ApiClient.instance.get('/user/stats');
       pendingCount.value = (data as Map)['pendingCount'] as int? ?? 0;
     } catch (_) {}
   }
   ```
   Call `fetchUserStats()` at the end of `fetchRooms()`.

2. **`home_screen.dart`** — `_SummaryRow`:
   - Add `final int pendingCount` parameter
   - Replace `value: '---'` with `value: '$pendingCount'`
   - In the `Obx(() => _SummaryRow(...))` call, pass `pendingCount: ctrl.pendingCount.value`

---

## Feature 9 — Expense Search in Room Detail
**Files:** `rooms_controller.dart`, `room_detail_screen.dart`

**Changes:**

1. **`rooms_controller.dart`** — add:
   ```dart
   final searchQuery = ''.obs;

   List<ExpenseModel> get filteredExpenses {
     if (searchQuery.value.isEmpty) return expenses;
     final q = searchQuery.value.toLowerCase();
     return expenses.where((e) =>
       e.name.toLowerCase().contains(q) ||
       e.category.toLowerCase().contains(q)
     ).toList();
   }
   ```

2. **`room_detail_screen.dart`**:
   - Add `_searchCtrl = TextEditingController()` and dispose it.
   - Add a search bar widget above the expenses list section (between "Expenses" section header and the expense cards). Styled as a `SEColors.surfaceDeep` container with `TextField`, `Icons.search_rounded` prefix icon, `SEColors.textMuted` hint "Search expenses...".
   - On `onChanged` → `ctrl.searchQuery.value = value`.
   - In the expenses `Obx`, use `ctrl.filteredExpenses` instead of `ctrl.expenses`.
   - Reset `searchQuery` to `''` in `dispose()`.

---

## Implementation Order
1. Feature 8 (Pending stat) — smallest, isolated
2. Feature 1 (Settle Up dialog) — 1 file, trivial
3. Feature 2 (Edit Expense) — datasource → repo → controller → screen
4. Feature 3 (Member join sound) — pubspec + asset + controller
5. Feature 7 (QR Code) — pubspec + room_detail screen
6. Feature 9 (Search) — controller + room_detail screen

## Verification
- `flutter pub get` after pubspec changes
- `flutter analyze` must pass with 0 errors
- Test each feature manually:
  - Feature 1: Balance screen → tap "Mark as Settled" → confirm dialog appears → confirm → button turns green
  - Feature 2: Expense detail → Edit → change name/amount → submit → expense updated in list
  - Feature 3: Have 2 devices/emulators in same room; user B joins → user A sees top snackbar + hears chime
  - Feature 7: Room detail → Invite button → bottom sheet with QR code + copy code button
  - Feature 8: Home screen → Pending tile shows number (not `---`)
  - Feature 9: Room detail → type in search bar → expense list filters live
