import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../expenses/data/models/expense_model.dart';
import '../../../rooms/data/models/room_member_model.dart';

class PersonSplitScreen extends StatefulWidget {
  const PersonSplitScreen({super.key});

  @override
  State<PersonSplitScreen> createState() => _PersonSplitScreenState();
}

class _PersonSplitScreenState extends State<PersonSplitScreen> {
  late final List<ExpenseModel>    _expenses;
  late final List<RoomMemberModel> _members;
  late final String                _roomName;
  late final double                _totalAmount;

  late String _selectedPersonId;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    _expenses    = (args['expenses']    as List?)?.cast<ExpenseModel>()    ?? [];
    _members     = (args['members']     as List?)?.cast<RoomMemberModel>() ?? [];
    _roomName    = args['roomName']    as String? ?? '';
    _totalAmount = args['totalAmount'] as double? ?? 0.0;
    final preSelected = args['selectedPersonId'] as String? ?? '';
    _selectedPersonId = (preSelected.isNotEmpty && _members.any((m) => m.userId == preSelected))
        ? preSelected
        : (_members.isNotEmpty ? _members.first.userId : '');
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text.trim().toLowerCase()));

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  RoomMemberModel? get _selectedMember =>
      _members.where((m) => m.userId == _selectedPersonId).firstOrNull;

  double get _equalShare =>
      _members.isEmpty ? 0 : _totalAmount / _members.length;

  double get _personPaid => _expenses
      .where((e) => e.paidById == _selectedPersonId)
      .fold(0.0, (s, e) => s + e.amount);

  List<ExpenseModel> get _filteredExpenses {
    final base = _expenses.where((e) {
      // Show expenses where person appears in splits OR paid
      final inSplits = e.splits.any((s) => s.userId == _selectedPersonId);
      final isPayer  = e.paidById == _selectedPersonId;
      return inSplits || isPayer;
    }).toList();

    if (_query.isEmpty) return base;
    return base
        .where((e) =>
            e.name.toLowerCase().contains(_query) ||
            e.category.toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBar(sw, sh),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: sw * 0.048),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: sh * 0.006),
                        _buildHeadline(sw, sh),
                        SizedBox(height: sh * 0.020),
                        _buildSplitBanner(sw, sh),
                        SizedBox(height: sh * 0.022),
                        _buildPersonChips(sw, sh),
                        SizedBox(height: sh * 0.022),
                        _buildPersonStats(sw, sh),
                        SizedBox(height: sh * 0.018),
                        _buildSearchBar(sw, sh),
                        SizedBox(height: sh * 0.016),
                        _buildExpenseList(sw, sh),
                        SizedBox(height: sh * 0.06),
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

  Widget _buildTopBar(double sw, double sh) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.048, vertical: sh * 0.016),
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
                Icons.arrow_back_rounded,
                color: SEColors.textSecondary,
                size: sw * 0.040,
              ),
            ),
          ),
          const Spacer(),
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
          const Spacer(),
          SizedBox(width: sw * 0.096),
        ],
      ),
    );
  }

  Widget _buildHeadline(double sw, double sh) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Split Detail',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.026,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.3,
            color: SEColors.textMuted,
          ),
        ),
        SizedBox(height: sh * 0.005),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$_roomName\n',
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.068,
                  fontWeight: FontWeight.w700,
                  color: SEColors.textPrimary,
                  height: 1.05,
                ),
              ),
              TextSpan(
                text: 'Per Person.',
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.068,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: SEColors.primary,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSplitBanner(double sw, double sh) {
    final share = _equalShare;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sw * 0.044, vertical: sh * 0.022),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            SEColors.primary,
            SEColors.primary.withValues(alpha: 0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(sw * 0.044),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.balance_rounded, color: Colors.white.withValues(alpha: 0.70), size: sw * 0.036),
              SizedBox(width: sw * 0.014),
              Text(
                'Equal Split — ₹${share.toStringAsFixed(0)} each',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.030,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          SizedBox(height: sh * 0.018),
          Row(
            mainAxisAlignment: _members.length <= 4
                ? MainAxisAlignment.spaceEvenly
                : MainAxisAlignment.start,
            children: _members.map((m) {
              return Padding(
                padding: EdgeInsets.only(right: sw * 0.024),
                child: Column(
                  children: [
                    Container(
                      width: sw * 0.110,
                      height: sw * 0.110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.40),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.initial,
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: sw * 0.038,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: sh * 0.006),
                    Text(
                      m.name.split(' ').first,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.024,
                        color: Colors.white.withValues(alpha: 0.80),
                      ),
                    ),
                    SizedBox(height: sh * 0.002),
                    Text(
                      '₹${share.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.028,
                        fontWeight: FontWeight.w700,
                        color: SEColors.accent,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonChips(double sw, double sh) {
    return SizedBox(
      height: sh * 0.052,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _members.length,
        separatorBuilder: (_, __) => SizedBox(width: sw * 0.018),
        itemBuilder: (_, i) {
          final m = _members[i];
          final selected = m.userId == _selectedPersonId;
          return GestureDetector(
            onTap: () => setState(() => _selectedPersonId = m.userId),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.036,
                vertical: sh * 0.010,
              ),
              decoration: BoxDecoration(
                color: selected ? SEColors.accent : SEColors.surfaceDeep,
                borderRadius: BorderRadius.circular(sw * 0.030),
                border: Border.all(
                  color: selected ? SEColors.accent : SEColors.inputBorder,
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: sw * 0.054,
                    height: sw * 0.054,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? SEColors.textDark.withValues(alpha: 0.15)
                          : SEColors.primary.withValues(alpha: 0.15),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      m.initial,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.026,
                        fontWeight: FontWeight.w700,
                        color: selected ? SEColors.textDark : SEColors.primaryLight,
                      ),
                    ),
                  ),
                  SizedBox(width: sw * 0.016),
                  Text(
                    m.name.split(' ').first,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.032,
                      fontWeight: FontWeight.w600,
                      color: selected ? SEColors.textDark : SEColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPersonStats(double sw, double sh) {
    final member = _selectedMember;
    if (member == null) return const SizedBox.shrink();

    final paid  = _personPaid;
    final share = _equalShare;
    final diff  = paid - share;
    final isOwed = diff >= 0;

    return Row(
      children: [
        Expanded(
          child: _StatsBox(
            label: 'TOTAL PAID',
            value: '₹${paid.toStringAsFixed(0)}',
            sub: 'Contributed to group',
            accent: false,
            sw: sw,
            sh: sh,
          ),
        ),
        SizedBox(width: sw * 0.024),
        Expanded(
          child: _StatsBox(
            label: 'EQUAL SHARE',
            value: '₹${share.toStringAsFixed(0)}',
            sub: isOwed
                ? 'Gets back ₹${diff.abs().toStringAsFixed(0)}'
                : 'Owes ₹${diff.abs().toStringAsFixed(0)}',
            accent: true,
            isPositive: isOwed,
            sw: sw,
            sh: sh,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(double sw, double sh) {
    return Container(
      height: sh * 0.056,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.030),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Row(
        children: [
          SizedBox(width: sw * 0.036),
          Icon(Icons.search_rounded, color: SEColors.textMuted, size: sw * 0.042),
          SizedBox(width: sw * 0.020),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.034,
                color: SEColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search expenses…',
                hintStyle: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.034,
                  color: SEColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              child: Padding(
                padding: EdgeInsets.only(right: sw * 0.028),
                child: Icon(Icons.close_rounded, color: SEColors.textMuted, size: sw * 0.036),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExpenseList(double sw, double sh) {
    final expenses = _filteredExpenses;

    if (expenses.isEmpty) {
      return Container(
        height: sh * 0.18,
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.044),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_rounded, color: SEColors.textMuted, size: sw * 0.10),
            SizedBox(height: sh * 0.010),
            Text(
              _query.isEmpty ? 'No expenses for this person' : 'No results found',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.034,
                color: SEColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: expenses.map((e) => _ExpenseRow(
        expense: e,
        personId: _selectedPersonId,
        sw: sw,
        sh: sh,
      )).toList(),
    );
  }
}

// ── Stat box ──────────────────────────────────────────────────────────────────

class _StatsBox extends StatelessWidget {
  final String label, value, sub;
  final bool accent, isPositive;
  final double sw, sh;

  const _StatsBox({
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
    required this.sw,
    required this.sh,
    this.isPositive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.038, vertical: sh * 0.018),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.036),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.022,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.005),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: sw * 0.052,
              fontWeight: FontWeight.w700,
              color: SEColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: sh * 0.006),
          if (accent)
            Text(
              sub,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.026,
                fontWeight: FontWeight.w500,
                color: isPositive ? SEColors.positive : SEColors.negative,
              ),
            )
          else
            Text(
              sub,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.026,
                color: SEColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Expense row ───────────────────────────────────────────────────────────────

class _ExpenseRow extends StatelessWidget {
  final ExpenseModel expense;
  final String personId;
  final double sw, sh;

  const _ExpenseRow({
    required this.expense,
    required this.personId,
    required this.sw,
    required this.sh,
  });

  IconData get _categoryIcon {
    switch (expense.category.toUpperCase()) {
      case 'FOOD':       return Icons.restaurant_rounded;
      case 'TRAVEL':     return Icons.flight_rounded;
      case 'STAY':       return Icons.hotel_rounded;
      case 'ACTIVITIES': return Icons.sports_rounded;
      case 'SHOPPING':   return Icons.shopping_bag_rounded;
      default:           return Icons.more_horiz_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPayer = expense.paidById == personId;
    final split   = expense.splits.where((s) => s.userId == personId).firstOrNull;
    final splitAmt = split?.amount ?? (expense.amount / (expense.splits.isEmpty ? 1 : expense.splits.length));

    final paidByLabel = isPayer
        ? 'You paid'
        : 'Paid by ${expense.paidByName}';

    return Container(
      margin: EdgeInsets.only(bottom: sh * 0.012),
      padding: EdgeInsets.symmetric(horizontal: sw * 0.038, vertical: sh * 0.016),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.036),
        border: Border.all(
          color: isPayer
              ? SEColors.positive.withValues(alpha: 0.25)
              : SEColors.inputBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          // Category icon
          Container(
            width: sw * 0.112,
            height: sw * 0.112,
            decoration: BoxDecoration(
              color: SEColors.categoryFg(expense.category).withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: SEColors.categoryFg(expense.category).withValues(alpha: 0.25),
                width: 1.0,
              ),
            ),
            child: Icon(
              _categoryIcon,
              size: sw * 0.048,
              color: SEColors.categoryFg(expense.category),
            ),
          ),
          SizedBox(width: sw * 0.030),

          // Name + paid by
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.name,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.036,
                    fontWeight: FontWeight.w600,
                    color: SEColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sh * 0.003),
                Row(
                  children: [
                    if (isPayer)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sw * 0.016,
                          vertical: sh * 0.002,
                        ),
                        decoration: BoxDecoration(
                          color: SEColors.positive.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(sw * 0.020),
                        ),
                        child: Text(
                          'You paid',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.024,
                            fontWeight: FontWeight.w600,
                            color: SEColors.positive,
                          ),
                        ),
                      )
                    else
                      Text(
                        paidByLabel,
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: sw * 0.026,
                          color: SEColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: sw * 0.016),

          // Amount + share
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                expense.formattedAmount,
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.040,
                  fontWeight: FontWeight.w700,
                  color: SEColors.textPrimary,
                ),
              ),
              SizedBox(height: sh * 0.003),
              Text(
                'Share ₹${splitAmt.toStringAsFixed(0)}',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.026,
                  color: SEColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Dot grid background ───────────────────────────────────────────────────────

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
