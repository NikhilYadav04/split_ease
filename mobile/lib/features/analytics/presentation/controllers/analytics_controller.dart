import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/cache/cache_service.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../expenses/data/models/expense_model.dart';
import '../../../expenses/data/models/expense_split_model.dart';
import '../../../expenses/data/repositories/expenses_repository_impl.dart';
import '../../../rooms/data/models/room_member_model.dart';
import '../../../rooms/data/models/room_model.dart';
import '../../../rooms/data/repositories/rooms_repository_impl.dart';

class AnalyticsCategoryItem {
  final String label;
  final double percent;
  final String formattedAmount;
  final Color color;
  const AnalyticsCategoryItem({
    required this.label,
    required this.percent,
    required this.formattedAmount,
    required this.color,
  });
}

class AnalyticsController extends GetxController {
  final _expRepo = ExpensesRepositoryImpl();
  final _repo    = RoomsRepositoryImpl();

  final navIndex = 0.obs;
  void onNavTap(int i) => navIndex.value = i;

  late final String roomId;
  final roomName       = ''.obs;
  final isLoading      = false.obs;
  final totalAmount    = 0.0.obs;
  final perPerson      = 0.0.obs;
  final dateRange      = '—'.obs;
  final daysLabel      = '0 days'.obs;
  final peopleLabel    = '0 people'.obs;
  final memberNames    = <String>[].obs;
  final membersData    = <RoomMemberModel>[].obs;
  final categoryBreakdown = <AnalyticsCategoryItem>[].obs;
  final dailySpending  = <double>[].obs;
  final topCategory    = '—'.obs;
  final topCategoryPercent = '—'.obs;
  final topCategoryIcon = Icons.more_horiz_rounded.obs;

  // ── Per-person mode ──────────────────────────────────────────────────────
  final analyticsMode    = 'overall'.obs; // 'overall' | 'person'
  final selectedPersonId = ''.obs;

  final personPaid               = 0.0.obs;
  final personShare              = 0.0.obs;
  final personCategoryBreakdown  = <AnalyticsCategoryItem>[].obs;
  final personDailySpending      = <double>[].obs;
  final personTopCategory        = '—'.obs;
  final personTopCategoryPercent = '—'.obs;
  final personTopCategoryIcon    = Icons.more_horiz_rounded.obs;

  // Raw data kept for per-person compute and navigation
  List<ExpenseModel>    _rawExpenses = [];
  List<RoomMemberModel> _rawMembers  = [];

  List<ExpenseModel>    get rawExpenses => _rawExpenses;
  List<RoomMemberModel> get rawMembers  => _rawMembers;

  String get formattedTotal       => '₹${totalAmount.value.toStringAsFixed(0)}';
  String get formattedPerPerson   => '₹${perPerson.value.toStringAsFixed(0)}';
  String get formattedPersonPaid  => '₹${personPaid.value.toStringAsFixed(0)}';
  String get formattedPersonShare => '₹${personShare.value.toStringAsFixed(0)}';

  @override
  void onInit() {
    super.onInit();
    roomId = Get.parameters['id'] ?? '';
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    roomName.value = args['roomName'] as String? ?? '';
    dailySpending.value = List.filled(14, 0.0);
    if (roomId.isNotEmpty) fetchAnalytics();
    ever(selectedPersonId, (_) => _computePersonStats());
  }

  void setMode(String mode) {
    analyticsMode.value = mode;
    if (mode == 'person') {
      if (selectedPersonId.value.isEmpty && _rawMembers.isNotEmpty) {
        selectedPersonId.value = _rawMembers.first.userId;
        // ever listener triggers _computePersonStats
      } else if (selectedPersonId.value.isNotEmpty) {
        _computePersonStats();
      }
    }
  }

  void selectPerson(String userId) => selectedPersonId.value = userId;

  Future<void> fetchAnalytics({bool force = false}) async {
    if (!force) {
      final cached =
          CacheService.instance.get<Map<String, dynamic>>('analytics_$roomId');
      if (cached != null) {
        _rawExpenses = cached['expenses'] as List<ExpenseModel>;
        final room   = cached['room'] as RoomModel;
        _rawMembers  = room.members;
        _computeStats(_rawExpenses, room);
        return;
      }
    }
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _expRepo.getExpenses(roomId),
        _repo.getRoomDetail(roomId),
      ]);
      final expenses = results[0] as List<ExpenseModel>;
      final room     = results[1] as RoomModel;
      _rawExpenses = expenses;
      _rawMembers  = room.members;
      CacheService.instance.set(
        'analytics_$roomId',
        {'expenses': expenses, 'room': room},
        ttl: const Duration(minutes: 10),
      );
      _computeStats(expenses, room);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void _computeStats(List<ExpenseModel> expenses, RoomModel room) {
    final members = room.members;
    membersData.value = members;
    memberNames.value = members.map((m) => m.name).toList();
    final count = members.isNotEmpty ? members.length : 1;
    peopleLabel.value = '$count ${count == 1 ? "person" : "people"}';

    if (expenses.isEmpty) {
      totalAmount.value = 0;
      perPerson.value   = 0;
      dateRange.value   = '—';
      daysLabel.value   = '0 days';
      categoryBreakdown.clear();
      dailySpending.value = List.filled(1, 0.0);
      topCategory.value        = '—';
      topCategoryPercent.value = '—';
      return;
    }

    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    totalAmount.value = total;
    perPerson.value   = total / count;

    final dates = expenses.map((e) => e.timestamp).toList()..sort();
    final fmt   = DateFormat('MMM d');
    dateRange.value = '${fmt.format(dates.first)} — ${fmt.format(dates.last)}';
    final days  = dates.last.difference(dates.first).inDays + 1;
    daysLabel.value = '$days ${days == 1 ? "day" : "days"}';

    final catMap = <String, double>{};
    for (final e in expenses) {
      catMap[e.category] = (catMap[e.category] ?? 0) + e.amount;
    }
    final sorted = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    categoryBreakdown.value = sorted.map((entry) {
      final pct = total > 0 ? entry.value / total * 100 : 0.0;
      return AnalyticsCategoryItem(
        label: _formatCategory(entry.key),
        percent: pct,
        formattedAmount: '₹${entry.value.toStringAsFixed(0)}',
        color: SEColors.categoryFg(entry.key),
      );
    }).toList();

    if (sorted.isNotEmpty) {
      final top = sorted.first;
      topCategory.value = _formatCategory(top.key);
      final pct = total > 0 ? (top.value / total * 100).round() : 0;
      topCategoryPercent.value = '$pct% of total spend';
      topCategoryIcon.value    = _categoryIcon(top.key);
    }

    final firstDay = DateTime(dates.first.year, dates.first.month, dates.first.day);
    final lastDay  = DateTime(dates.last.year,  dates.last.month,  dates.last.day);
    final barCount = lastDay.difference(firstDay).inDays + 1;
    final barData  = List.filled(barCount, 0.0);
    for (final e in expenses) {
      final eDay = DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day);
      final idx  = eDay.difference(firstDay).inDays;
      if (idx >= 0 && idx < barCount) barData[idx] += e.amount;
    }
    dailySpending.value = barData;

    // Auto-init per-person if already in that mode
    if (analyticsMode.value == 'person') {
      if (selectedPersonId.value.isEmpty && _rawMembers.isNotEmpty) {
        selectedPersonId.value = _rawMembers.first.userId;
      } else if (selectedPersonId.value.isNotEmpty) {
        _computePersonStats();
      }
    }
  }

  void _computePersonStats() {
    final pid = selectedPersonId.value;
    if (pid.isEmpty || _rawExpenses.isEmpty || _rawMembers.isEmpty) return;

    final count = _rawMembers.length;
    final total = _rawExpenses.fold(0.0, (s, e) => s + e.amount);

    personPaid.value  = _rawExpenses
        .where((e) => e.paidById == pid)
        .fold(0.0, (s, e) => s + e.amount);
    personShare.value = total / count;

    // Expenses where this person has a split entry
    final personExpenses = _rawExpenses
        .where((e) => e.splits.any((s) => s.userId == pid))
        .toList();

    // Category breakdown from their split amounts
    final catMap = <String, double>{};
    for (final e in personExpenses) {
      final split = e.splits.firstWhere(
        (s) => s.userId == pid,
        orElse: () => ExpenseSplitModel(
          id: '', expenseId: '', userId: '', userName: '', amount: 0,
        ),
      );
      if (split.amount > 0) {
        catMap[e.category] = (catMap[e.category] ?? 0) + split.amount;
      }
    }

    final personTotal = catMap.values.fold(0.0, (s, v) => s + v);
    final sorted = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    personCategoryBreakdown.value = sorted.map((entry) {
      final pct = personTotal > 0 ? entry.value / personTotal * 100 : 0.0;
      return AnalyticsCategoryItem(
        label: _formatCategory(entry.key),
        percent: pct,
        formattedAmount: '₹${entry.value.toStringAsFixed(0)}',
        color: SEColors.categoryFg(entry.key),
      );
    }).toList();

    if (sorted.isNotEmpty) {
      final top = sorted.first;
      personTopCategory.value = _formatCategory(top.key);
      final pct = personTotal > 0 ? (top.value / personTotal * 100).round() : 0;
      personTopCategoryPercent.value = '$pct% of their spend';
      personTopCategoryIcon.value    = _categoryIcon(top.key);
    } else {
      personTopCategory.value        = '—';
      personTopCategoryPercent.value = '—';
      personTopCategoryIcon.value    = Icons.more_horiz_rounded;
    }

    // Daily spending — person's split amount per day
    if (_rawExpenses.isEmpty) {
      personDailySpending.value = [0.0];
      return;
    }

    final dates    = _rawExpenses.map((e) => e.timestamp).toList()..sort();
    final firstDay = DateTime(dates.first.year, dates.first.month, dates.first.day);
    final lastDay  = DateTime(dates.last.year,  dates.last.month,  dates.last.day);
    final barCount = lastDay.difference(firstDay).inDays + 1;
    final barData  = List.filled(barCount, 0.0);

    for (final e in personExpenses) {
      final split = e.splits.firstWhere(
        (s) => s.userId == pid,
        orElse: () => ExpenseSplitModel(
          id: '', expenseId: '', userId: '', userName: '', amount: 0,
        ),
      );
      final eDay = DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day);
      final idx  = eDay.difference(firstDay).inDays;
      if (idx >= 0 && idx < barCount) barData[idx] += split.amount;
    }
    personDailySpending.value = barData;
  }

  static String _formatCategory(String raw) {
    switch (raw.toUpperCase()) {
      case 'FOOD':       return 'Food & Dining';
      case 'TRAVEL':     return 'Travel';
      case 'STAY':       return 'Accommodation';
      case 'ACTIVITIES': return 'Activities';
      case 'SHOPPING':   return 'Shopping';
      default:           return 'Others';
    }
  }

  static IconData _categoryIcon(String raw) {
    switch (raw.toUpperCase()) {
      case 'FOOD':       return Icons.restaurant_rounded;
      case 'TRAVEL':     return Icons.flight_rounded;
      case 'STAY':       return Icons.hotel_rounded;
      case 'ACTIVITIES': return Icons.sports_rounded;
      case 'SHOPPING':   return Icons.shopping_bag_rounded;
      default:           return Icons.more_horiz_rounded;
    }
  }
}
