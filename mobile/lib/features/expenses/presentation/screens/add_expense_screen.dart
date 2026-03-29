import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../shared/widgets/category_chip.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../expenses/data/models/expense_model.dart';
import '../../../rooms/data/models/room_member_model.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../controllers/expenses_controller.dart';

const _categories = [
  {'label': 'FOOD', 'icon': Icons.restaurant_rounded},
  {'label': 'TRAVEL', 'icon': Icons.flight_rounded},
  {'label': 'STAY', 'icon': Icons.hotel_rounded},
  {'label': 'ACTIVITIES', 'icon': Icons.local_activity_rounded},
  {'label': 'SHOPPING', 'icon': Icons.shopping_bag_rounded},
  {'label': 'OTHERS', 'icon': Icons.more_horiz_rounded},
];

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen>
    with SingleTickerProviderStateMixin {
  int _selectedCategory = 0;
  int _selectedPaidBy = 0;
  late TabController _tabCtrl;
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _editMode = false;

  List<RoomMemberModel> _memberModels = [];
  List<Map<String, dynamic>> _participants = [];
  List<bool> _selectedParticipants = [];
  List<TextEditingController> _customCtrls = [];

  List<String> get _memberNames => _memberModels.map((m) => m.name).toList();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
    _loadMembersAndUser();
  }

  Future<void> _loadMembersAndUser() async {
    final user = await AuthService.instance.getUser();
    final uid = user?['id'] as String? ?? '';
    final members =
        Get.find<RoomsController>().currentRoom.value?.members ?? [];

    if (!mounted) return;
    setState(() {
      _memberModels = members;
      _participants = members
          .map((m) => {'name': m.name, 'isYou': m.userId == uid})
          .toList();
      _selectedParticipants = List.filled(members.length, true);
      _customCtrls = List.generate(
        members.length,
        (_) => TextEditingController(),
      );
    });

    // Apply edit-mode prefill after members are ready
    final args = Get.arguments as Map?;
    if (args?['editMode'] == true) {
      _editMode = true;
      final expense = args!['expense'] as ExpenseModel?;
      if (expense != null) {
        _amountCtrl.text = expense.amount.toStringAsFixed(0);
        _descCtrl.text = expense.name;
        final catIdx = _categories.indexWhere(
          (c) =>
              (c['label'] as String).toUpperCase() ==
              expense.category.toUpperCase(),
        );
        if (mounted) {
          setState(() => _selectedCategory = catIdx >= 0 ? catIdx : 0);
        }
        if (expense.splitType == AppConstants.splitTypeCustom) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _tabCtrl.animateTo(1),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _amountCtrl.dispose();
    _descCtrl.dispose();
    for (final c in _customCtrls) c.dispose();
    super.dispose();
  }

  double get _totalAmount =>
      double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;

  int get _selectedCount => _selectedParticipants.where((b) => b).length;

  String _equalShare(int index) {
    if (!_selectedParticipants[index]) return '—';
    if (_selectedCount == 0 || _totalAmount == 0) return '₹0';
    final share = _totalAmount / _selectedCount;
    return '₹${share.toStringAsFixed(0)}';
  }

  double get _customTotal => _customCtrls.fold(
    0,
    (s, c) => s + (double.tryParse(c.text.replaceAll(',', '')) ?? 0),
  );

  double get _customRemaining => _totalAmount - _customTotal;

  void _submit(double sw, double sh) {
    if (_totalAmount == 0) {
      Get.snackbar(
        '',
        'Please enter an amount before adding.',
        messageText: const Text(
          'Please enter an amount before adding.',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 14,
            color: SEColors.textPrimary,
          ),
        ),
        titleText: const SizedBox.shrink(),
        backgroundColor: SEColors.surfaceDeep,
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
      return;
    }
    if (_memberModels.isEmpty) return;
    final roomId = Get.parameters['id'] ?? '';
    final category = (_categories[_selectedCategory]['label'] as String)
        .toUpperCase();
    final paidById = _memberModels[_selectedPaidBy].userId;
    final splitType = _tabCtrl.index == 0
        ? AppConstants.splitTypeEqual
        : AppConstants.splitTypeCustom;
    final participants = <Map<String, dynamic>>[];
    for (var i = 0; i < _memberModels.length; i++) {
      if (!_selectedParticipants[i]) continue;
      final entry = <String, dynamic>{'userId': _memberModels[i].userId};
      if (splitType == AppConstants.splitTypeCustom) {
        final amt =
            double.tryParse(_customCtrls[i].text.replaceAll(',', '')) ?? 0;
        entry['customAmount'] = amt;
      }
      participants.add(entry);
    }
    final expenseName = _descCtrl.text.trim().isEmpty
        ? category
        : _descCtrl.text.trim();
    if (_editMode) {
      final expense = (Get.arguments as Map?)?['expense'] as ExpenseModel?;
      if (expense == null) return;
      Get.find<ExpensesController>().updateExpense(
        roomId: roomId,
        expenseId: expense.id,
        name: expenseName,
        category: category,
        amount: _totalAmount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
      );
    } else {
      Get.find<ExpensesController>().addExpense(
        roomId: roomId,
        name: expenseName,
        category: category,
        amount: _totalAmount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              children: [
                _TopBar(sw: sw, sh: sh, editMode: _editMode),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: sw * 0.048),
                    child: Column(
                      children: [
                        SizedBox(height: sh * 0.014),

                        // ── Amount display (fixed ₹ overflow) ──────────────
                        _AmountDisplay(
                          ctrl: _amountCtrl,
                          sw: sw,
                          sh: sh,
                          memberCount: _memberModels.length,
                          onChanged: () => setState(() {}),
                        ),

                        SizedBox(height: sh * 0.018),

                        // ── Description ────────────────────────────────────
                        _DescriptionField(
                          sw: sw,
                          sh: sh,
                          controller: _descCtrl,
                        ),

                        SizedBox(height: sh * 0.018),

                        // ── Paid by ────────────────────────────────────────
                        _PaidBySelector(
                          members: _memberNames,
                          selectedIndex: _selectedPaidBy,
                          sw: sw,
                          sh: sh,
                          onSelect: (i) => setState(() => _selectedPaidBy = i),
                        ),

                        SizedBox(height: sh * 0.024),

                        // ── Category ───────────────────────────────────────
                        _CategorySection(
                          selectedIndex: _selectedCategory,
                          sw: sw,
                          sh: sh,
                          onSelect: (i) =>
                              setState(() => _selectedCategory = i),
                        ),

                        SizedBox(height: sh * 0.024),

                        // ── Split ──────────────────────────────────────────
                        _SplitSection(
                          tabCtrl: _tabCtrl,
                          participants: _participants,
                          selectedParticipants: _selectedParticipants,
                          customCtrls: _customCtrls,
                          equalShare: _equalShare,
                          customRemaining: _customRemaining,
                          totalAmount: _totalAmount,
                          onToggleParticipant: (i, v) {
                            final next = List<bool>.from(_selectedParticipants);
                            next[i] = v;
                            if (next.where((b) => b).isEmpty) return;
                            setState(() => _selectedParticipants = next);
                          },
                          onCustomChanged: () => setState(() {}),
                          sw: sw,
                          sh: sh,
                        ),

                        SizedBox(height: sh * 0.028),

                        Obx(
                          () => SEPrimaryButton(
                            label: _editMode ? 'Save Changes' : 'Add Expense',
                            onTap: () => _submit(sw, sh),
                            sw: sw,
                            sh: sh,
                            icon: _editMode
                                ? Icons.check_rounded
                                : Icons.receipt_long_rounded,
                            isLoading: Get.find<ExpensesController>()
                                .isSubmitting
                                .value,
                            accent: true,
                          ),
                        ),

                        SizedBox(height: sh * 0.04),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final double sw, sh;
  final bool editMode;
  const _TopBar({required this.sw, required this.sh, this.editMode = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.048,
        vertical: sh * 0.016,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: sw * 0.096,
              height: sw * 0.096,
              decoration: BoxDecoration(
                border: Border.all(color: SEColors.greyLight, width: 1.0),
                borderRadius: BorderRadius.circular(sw * 0.024),
              ),
              child: Icon(
                Icons.close_rounded,
                color: SEColors.textSecondary,
                size: sw * 0.042,
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_rounded,
                size: sw * 0.036,
                color: SEColors.primaryLight,
              ),
              SizedBox(width: sw * 0.016),
              Text(
                editMode ? 'Edit Expense' : 'New Expense',
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.040,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: SEColors.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(width: sw * 0.096),
        ],
      ),
    );
  }
}

/// Fixed: ₹ symbol is a sibling widget, NOT prefixText — no overflow possible.
class _AmountDisplay extends StatelessWidget {
  final TextEditingController ctrl;
  final double sw, sh;
  final int memberCount;
  final VoidCallback onChanged;
  const _AmountDisplay({
    required this.ctrl,
    required this.sw,
    required this.sh,
    required this.memberCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        sw * 0.042,
        sh * 0.020,
        sw * 0.042,
        sh * 0.024,
      ),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.048),
        border: Border.all(
          color: SEColors.primary.withValues(alpha: 0.22),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Text(
            'HOW MUCH?',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.022,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.4,
              color: SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.008),

          // ₹ as a Row sibling — never bleeds outside the card
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(right: sw * 0.018, top: sh * 0.006),
                child: Text(
                  '₹',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.058,
                    fontWeight: FontWeight.w600,
                    color: SEColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: ctrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: sw * 0.110,
                    fontWeight: FontWeight.w700,
                    color: SEColors.primary,
                  ),
                  textAlign: TextAlign.center,
                  cursorColor: SEColors.primary,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    hintStyle: TextStyle(
                      color: SEColors.textMuted,
                      fontFamily: 'Playfair Display',
                      fontSize: sw * 0.110,
                      fontWeight: FontWeight.w700,
                    ),
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),

          // Live per-person preview
          if (ctrl.text.isNotEmpty && double.tryParse(ctrl.text) != null) ...[
            SizedBox(height: sh * 0.006),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.028,
                vertical: sh * 0.005,
              ),
              decoration: BoxDecoration(
                color: SEColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(sw * 0.022),
              ),
              child: Text(
                '≈ ₹${(double.parse(ctrl.text) / (memberCount < 1 ? 1 : memberCount)).toStringAsFixed(0)} / person · $memberCount people',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.028,
                  fontWeight: FontWeight.w500,
                  color: SEColors.primaryLight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  final double sw, sh;
  final TextEditingController? controller;
  const _DescriptionField({
    required this.sw,
    required this.sh,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.034),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: sw * 0.038),
            child: Icon(
              Icons.notes_rounded,
              size: sw * 0.042,
              color: SEColors.textMuted,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.038,
                color: SEColors.textPrimary,
              ),
              cursorColor: SEColors.primary,
              decoration: InputDecoration(
                hintText: 'What was it for?',
                hintStyle: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.038,
                  color: SEColors.textMuted,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: sw * 0.028,
                  vertical: sh * 0.018,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paid-by horizontal selector (new widget)
class _PaidBySelector extends StatelessWidget {
  final List<String> members;
  final int selectedIndex;
  final double sw, sh;
  final ValueChanged<int> onSelect;

  const _PaidBySelector({
    required this.members,
    required this.selectedIndex,
    required this.sw,
    required this.sh,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PAID BY',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.022,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: SEColors.textMuted,
          ),
        ),
        SizedBox(height: sh * 0.010),
        SizedBox(
          height: sh * 0.072,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: members.length,
            separatorBuilder: (_, __) => SizedBox(width: sw * 0.022),
            itemBuilder: (_, i) {
              final isSelected = selectedIndex == i;
              return GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(horizontal: sw * 0.032),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SEColors.primary.withValues(alpha: 0.14)
                        : SEColors.surfaceDeep,
                    borderRadius: BorderRadius.circular(sw * 0.028),
                    border: Border.all(
                      color: isSelected
                          ? SEColors.primary.withValues(alpha: 0.45)
                          : SEColors.inputBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: sw * 0.072,
                        height: sw * 0.072,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? SEColors.primary.withValues(alpha: 0.18)
                              : SEColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          members[i][0].toUpperCase(),
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.026,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? SEColors.primary
                                : SEColors.primaryLight,
                          ),
                        ),
                      ),
                      SizedBox(width: sw * 0.018),
                      Text(
                        members[i],
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: sw * 0.034,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? SEColors.primaryLight
                              : SEColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  final int selectedIndex;
  final double sw, sh;
  final ValueChanged<int> onSelect;
  const _CategorySection({
    required this.selectedIndex,
    required this.sw,
    required this.sh,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CATEGORY',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.022,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: SEColors.textMuted,
          ),
        ),
        SizedBox(height: sh * 0.012),
        SizedBox(
          height: sh * 0.108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => SizedBox(width: sw * 0.028),
            itemBuilder: (_, i) {
              final c = _categories[i];
              return SECategoryChip(
                label: c['label'] as String,
                icon: c['icon'] as IconData,
                selected: selectedIndex == i,
                sw: sw,
                sh: sh,
                onTap: () => onSelect(i),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SplitSection extends StatelessWidget {
  final TabController tabCtrl;
  final List<Map<String, dynamic>> participants;
  final List<bool> selectedParticipants;
  final List<TextEditingController> customCtrls;
  final String Function(int) equalShare;
  final double customRemaining;
  final double totalAmount;
  final void Function(int, bool) onToggleParticipant;
  final VoidCallback onCustomChanged;
  final double sw, sh;

  const _SplitSection({
    required this.tabCtrl,
    required this.participants,
    required this.selectedParticipants,
    required this.customCtrls,
    required this.equalShare,
    required this.customRemaining,
    required this.totalAmount,
    required this.onToggleParticipant,
    required this.onCustomChanged,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'SPLIT',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.022,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.4,
                color: SEColors.textMuted,
              ),
            ),
            const Spacer(),
            // participant count pill
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.022,
                vertical: sh * 0.004,
              ),
              decoration: BoxDecoration(
                color: SEColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(sw * 0.022),
              ),
              child: Text(
                '${participants.where((p) => selectedParticipants[participants.indexOf(p)]).length} of ${participants.length} people',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.026,
                  fontWeight: FontWeight.w600,
                  color: SEColors.primaryLight,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: sh * 0.012),
        _SegmentedControl(tabCtrl: tabCtrl, sw: sw, sh: sh),
        SizedBox(height: sh * 0.016),
        IndexedStack(
          index: tabCtrl.index,
          children: [
            _EqualList(
              participants: participants,
              selectedParticipants: selectedParticipants,
              equalShare: equalShare,
              onToggle: onToggleParticipant,
              sw: sw,
              sh: sh,
            ),
            _CustomList(
              participants: participants,
              customCtrls: customCtrls,
              customRemaining: customRemaining,
              totalAmount: totalAmount,
              onChanged: onCustomChanged,
              sw: sw,
              sh: sh,
            ),
          ],
        ),
      ],
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  final TabController tabCtrl;
  final double sw, sh;
  const _SegmentedControl({
    required this.tabCtrl,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: sh * 0.056,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.030),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      padding: EdgeInsets.all(sw * 0.010),
      child: Row(
        children: [
          _SegTab(
            label: 'Equal',
            icon: Icons.balance_rounded,
            index: 0,
            tabCtrl: tabCtrl,
            sw: sw,
          ),
          _SegTab(
            label: 'Custom',
            icon: Icons.tune_rounded,
            index: 1,
            tabCtrl: tabCtrl,
            sw: sw,
          ),
        ],
      ),
    );
  }
}

class _SegTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final int index;
  final TabController tabCtrl;
  final double sw;
  const _SegTab({
    required this.label,
    required this.icon,
    required this.index,
    required this.tabCtrl,
    required this.sw,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = tabCtrl.index == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => tabCtrl.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isActive
                ? SEColors.primary.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(sw * 0.022),
            border: isActive
                ? Border.all(
                    color: SEColors.primary.withValues(alpha: 0.40),
                    width: 1.0,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: sw * 0.034,
                color: isActive ? SEColors.primaryLight : SEColors.textMuted,
              ),
              SizedBox(width: sw * 0.012),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.034,
                  fontWeight: FontWeight.w600,
                  color: isActive ? SEColors.primaryLight : SEColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParticipantRowBase extends StatelessWidget {
  final String name;
  final bool isYou;
  final Widget trailing;
  final double sw, sh;

  const _ParticipantRowBase({
    required this.name,
    required this.isYou,
    required this.trailing,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: sh * 0.078,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.028),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      margin: EdgeInsets.only(bottom: sh * 0.008),
      padding: EdgeInsets.symmetric(horizontal: sw * 0.032),
      child: Row(
        children: [
          Container(
            width: sw * 0.094,
            height: sw * 0.094,
            decoration: BoxDecoration(
              color: isYou
                  ? SEColors.primary.withValues(alpha: 0.18)
                  : SEColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: isYou
                    ? SEColors.primary.withValues(alpha: 0.40)
                    : SEColors.primary.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.036,
                fontWeight: FontWeight.w700,
                color: isYou ? SEColors.primary : SEColors.primaryLight,
              ),
            ),
          ),
          SizedBox(width: sw * 0.026),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.036,
                    fontWeight: FontWeight.w600,
                    color: SEColors.textPrimary,
                  ),
                ),
                Text(
                  isYou ? 'You' : 'Friend',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.026,
                    color: SEColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _EqualList extends StatelessWidget {
  final List<Map<String, dynamic>> participants;
  final List<bool> selectedParticipants;
  final String Function(int) equalShare;
  final void Function(int, bool) onToggle;
  final double sw, sh;

  const _EqualList({
    required this.participants,
    required this.selectedParticipants,
    required this.equalShare,
    required this.onToggle,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...List.generate(participants.length, (i) {
          final p = participants[i];
          final name = p['name'] as String;
          final isYou = p['isYou'] as bool;
          final isSel = selectedParticipants[i];

          return _ParticipantRowBase(
            name: name,
            isYou: isYou,
            sw: sw,
            sh: sh,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: sw * 0.190,
                  height: sh * 0.038,
                  decoration: BoxDecoration(
                    color: isSel
                        ? SEColors.primary.withValues(alpha: 0.10)
                        : SEColors.background,
                    borderRadius: BorderRadius.circular(sw * 0.018),
                    border: Border.all(
                      color: isSel
                          ? SEColors.primary.withValues(alpha: 0.30)
                          : SEColors.inputBorder,
                      width: 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    equalShare(i),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.030,
                      fontWeight: FontWeight.w700,
                      color: isSel ? SEColors.primaryLight : SEColors.textMuted,
                    ),
                  ),
                ),
                SizedBox(width: sw * 0.014),
                GestureDetector(
                  onTap: () => onToggle(i, !isSel),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: sw * 0.056,
                    height: sw * 0.056,
                    decoration: BoxDecoration(
                      color: isSel ? SEColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(sw * 0.014),
                      border: Border.all(
                        color: isSel ? SEColors.primary : SEColors.greyLight,
                        width: 1.5,
                      ),
                    ),
                    child: isSel
                        ? Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: sw * 0.034,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _CustomList extends StatelessWidget {
  final List<Map<String, dynamic>> participants;
  final List<TextEditingController> customCtrls;
  final double customRemaining;
  final double totalAmount;
  final VoidCallback onChanged;
  final double sw, sh;

  const _CustomList({
    required this.participants,
    required this.customCtrls,
    required this.customRemaining,
    required this.totalAmount,
    required this.onChanged,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    final balanced = customRemaining.abs() < 0.01 && totalAmount > 0;

    return Column(
      children: [
        ...List.generate(participants.length, (i) {
          final p = participants[i];
          final name = p['name'] as String;
          final isYou = p['isYou'] as bool;

          return _ParticipantRowBase(
            name: name,
            isYou: isYou,
            sw: sw,
            sh: sh,
            trailing: SizedBox(
              width: sw * 0.220,
              height: sh * 0.038,
              child: TextField(
                controller: customCtrls[i],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.032,
                  fontWeight: FontWeight.w700,
                  color: SEColors.primaryLight,
                ),
                cursorColor: SEColors.primary,
                decoration: InputDecoration(
                  hintText: '₹0',
                  hintStyle: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.032,
                    color: SEColors.textMuted,
                  ),
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(sw * 0.018),
                    borderSide: BorderSide(color: SEColors.inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(sw * 0.018),
                    borderSide: BorderSide(color: SEColors.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(sw * 0.018),
                    borderSide: BorderSide(color: SEColors.primary, width: 1.5),
                  ),
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
          );
        }),

        SizedBox(height: sh * 0.012),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.036,
            vertical: sh * 0.012,
          ),
          decoration: BoxDecoration(
            color: totalAmount == 0
                ? SEColors.surfaceDeep
                : balanced
                ? SEColors.positive.withValues(alpha: 0.08)
                : SEColors.negative.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(sw * 0.024),
            border: Border.all(
              color: totalAmount == 0
                  ? SEColors.inputBorder
                  : balanced
                  ? SEColors.positive.withValues(alpha: 0.28)
                  : SEColors.negative.withValues(alpha: 0.28),
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                balanced
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: sw * 0.038,
                color: totalAmount == 0
                    ? SEColors.textMuted
                    : balanced
                    ? SEColors.positive
                    : SEColors.negative,
              ),
              SizedBox(width: sw * 0.018),
              Expanded(
                child: Text(
                  totalAmount == 0
                      ? 'Enter total amount first'
                      : balanced
                      ? 'Perfectly balanced!'
                      : customRemaining > 0
                      ? 'Remaining: ₹${customRemaining.toStringAsFixed(0)}'
                      : 'Over by: ₹${(-customRemaining).toStringAsFixed(0)}',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.032,
                    fontWeight: FontWeight.w600,
                    color: totalAmount == 0
                        ? SEColors.textMuted
                        : balanced
                        ? SEColors.positive
                        : SEColors.negative,
                  ),
                ),
              ),
              if (!balanced && totalAmount > 0 && customRemaining > 0)
                GestureDetector(
                  onTap: () {}, // could auto-fill remainder
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sw * 0.022,
                      vertical: sh * 0.004,
                    ),
                    decoration: BoxDecoration(
                      color: SEColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(sw * 0.016),
                      border: Border.all(
                        color: SEColors.primary.withValues(alpha: 0.30),
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      'Auto-fill',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.026,
                        fontWeight: FontWeight.w600,
                        color: SEColors.primaryLight,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF6C63FF).withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;
    const sp = 28.0;
    for (double x = sp; x < size.width; x += sp) {
      for (double y = sp; y < size.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 1.2, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => false;
}
