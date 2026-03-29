import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/expense_card.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../expenses/data/models/expense_model.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';

class ExpenseDetailScreen extends StatefulWidget {
  const ExpenseDetailScreen({super.key});

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  static String _monthName(int month) {
    const names = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return names[month];
  }

  void _confirmDelete(ExpenseModel expense) {
    final roomId = Get.parameters['id'] ?? '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SEColors.surfaceDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Expense',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
            color: SEColors.textPrimary,
          ),
        ),
        content: Text(
          'Delete "${expense.name}"? This cannot be undone.',
          style: const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 14,
            color: SEColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'DM Sans',
                color: SEColors.textMuted,
              ),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: Get.find<RoomsController>().isDeletingExpense.value
                  ? null
                  : () {
                      Navigator.pop(ctx);
                      Get.find<RoomsController>()
                          .deleteExpense(roomId, expense.id);
                    },
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontWeight: FontWeight.w700,
                  color: SEColors.negative,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final bool isTablet = sw > 600;
    final expense = Get.arguments as ExpenseModel?;

    final name = expense?.name ?? 'Expense';
    final amount = expense?.formattedAmount ?? '₹0';
    final category = expense?.category ?? 'OTHERS';
    final paidBy = expense?.paidByName ?? '—';
    final splits = expense?.splits ?? [];
    final splitLabel = expense?.splitType == AppConstants.splitTypeCustom ? 'custom' : 'equal';
    final dateStr = expense != null
        ? '${_monthName(expense.timestamp.month)} ${expense.timestamp.day}, ${expense.timestamp.year}'
        : '—';

    final iconColor = SEExpenseCard.iconFgColor(category);
    final iconBg = SEExpenseCard.iconBgColor(category);
    final roomId = Get.parameters['id'] ?? '';
    final expenseId = expense?.id ?? '';

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              children: [
                // ── App bar (identical to RoomDetailScreen) ─────────────────
                _AppBar(sw: sw, sh: sh, paidBy: paidBy),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? sw * 0.05 : sw * 0.048,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Hero banner (mirrors _HeroBanner in RoomDetail) ──
                        _ExpenseHeroBanner(
                          sw: sw,
                          sh: sh,
                          name: name,
                          amount: amount,
                          category: category,
                          paidBy: paidBy,
                          iconColor: iconColor,
                          iconBg: iconBg,
                          roomId: roomId,
                          expenseId: expenseId,
                          date: dateStr,
                          expense: expense,
                          onDelete: expense != null
                              ? () => _confirmDelete(expense)
                              : () {},
                        ),

                        SizedBox(height: sh * 0.028),

                        // ── Split breakdown section ──────────────────────────
                        _SectionRow(
                          left: 'Split Breakdown',
                          right: '${splits.length} people · $splitLabel',
                          sw: sw,
                          sh: sh,
                        ),
                        SizedBox(height: sh * 0.014),

                        Container(
                          decoration: BoxDecoration(
                            color: SEColors.surfaceDeep,
                            borderRadius: BorderRadius.circular(sw * 0.036),
                            border: Border.all(
                              color: SEColors.inputBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            children: splits.asMap().entries.map((entry) {
                              final i = entry.key;
                              final s = entry.value;
                              final isLast = i == splits.length - 1;
                              return Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: sw * 0.042,
                                      vertical: sh * 0.016,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: sw * 0.086,
                                          height: sw * 0.086,
                                          decoration: BoxDecoration(
                                            color: SEColors.primary.withValues(
                                              alpha: 0.10,
                                            ),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: SEColors.primary
                                                  .withValues(alpha: 0.20),
                                              width: 1.0,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            s.userName.isNotEmpty ? s.userName[0].toUpperCase() : '?',
                                            style: TextStyle(
                                              fontFamily: 'DM Sans',
                                              fontSize: sw * 0.030,
                                              fontWeight: FontWeight.w700,
                                              color: SEColors.primaryLight,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: sw * 0.026),
                                        Expanded(
                                          child: Text(
                                            s.userName,
                                            style: TextStyle(
                                              fontFamily: 'DM Sans',
                                              fontSize: sw * 0.036,
                                              fontWeight: FontWeight.w500,
                                              color: SEColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: sw * 0.022,
                                            vertical: sh * 0.005,
                                          ),
                                          decoration: BoxDecoration(
                                            color: SEColors.primary.withValues(
                                              alpha: 0.08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              sw * 0.022,
                                            ),
                                          ),
                                          child: Text(
                                            '₹${s.amount.toStringAsFixed(0)}',
                                            style: TextStyle(
                                              fontFamily: 'DM Sans',
                                              fontSize: sw * 0.034,
                                              fontWeight: FontWeight.w700,
                                              color: SEColors.primaryLight,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    Divider(
                                      color: SEColors.divider.withValues(
                                        alpha: 0.4,
                                      ),
                                      height: 1,
                                      indent: sw * 0.042,
                                      endIndent: sw * 0.042,
                                    ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),

                        SizedBox(height: sh * 0.026),

                        // ── Details section ──────────────────────────────────
                        _SectionRow(
                          left: 'Details',
                          right: dateStr,
                          sw: sw,
                          sh: sh,
                        ),
                        SizedBox(height: sh * 0.014),

                        Container(
                          decoration: BoxDecoration(
                            color: SEColors.surfaceDeep,
                            borderRadius: BorderRadius.circular(sw * 0.036),
                            border: Border.all(
                              color: SEColors.inputBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            children: [
                              _DetailTile(
                                icon: Icons.person_rounded,
                                label: 'Paid by',
                                value: paidBy,
                                sw: sw,
                                sh: sh,
                              ),
                              Divider(
                                color: SEColors.divider.withValues(alpha: 0.4),
                                height: 1,
                                indent: sw * 0.042,
                                endIndent: sw * 0.042,
                              ),
                              _DetailTile(
                                icon: Icons.calendar_today_rounded,
                                label: 'Date',
                                value: dateStr,
                                sw: sw,
                                sh: sh,
                              ),
                              Divider(
                                color: SEColors.divider.withValues(alpha: 0.4),
                                height: 1,
                                indent: sw * 0.042,
                                endIndent: sw * 0.042,
                              ),
                              _DetailTile(
                                icon: SEExpenseCard.categoryIcon(category),
                                label: 'Category',
                                value: category,
                                valueColor: iconColor,
                                sw: sw,
                                sh: sh,
                              ),
                              if (expense?.description != null &&
                                  expense!.description!.isNotEmpty) ...[
                                Divider(
                                  color: SEColors.divider.withValues(alpha: 0.4),
                                  height: 1,
                                  indent: sw * 0.042,
                                  endIndent: sw * 0.042,
                                ),
                                _DetailTile(
                                  icon: Icons.notes_rounded,
                                  label: 'Notes',
                                  value: expense.description!,
                                  sw: sw,
                                  sh: sh,
                                ),
                              ],
                            ],
                          ),
                        ),

                        SizedBox(height: sh * 0.030),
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

/// App bar — mirrors _AppBar in RoomDetailScreen
class _AppBar extends StatelessWidget {
  final double sw, sh;
  final String paidBy;
  const _AppBar({required this.sw, required this.sh, required this.paidBy});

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
                Icons.arrow_back_rounded,
                color: SEColors.textSecondary,
                size: sw * 0.040,
              ),
            ),
          ),
          const Spacer(),
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
          const Spacer(),
          // Paid-by avatar pill (mirrors the user avatar in RoomDetail app bar)
          Container(
            width: sw * 0.096,
            height: sw * 0.096,
            decoration: BoxDecoration(
              color: SEColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: SEColors.primary.withValues(alpha: 0.30),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              paidBy.isNotEmpty ? paidBy[0].toUpperCase() : '?',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.036,
                fontWeight: FontWeight.w700,
                color: SEColors.primaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero banner — mirrors _HeroBanner in RoomDetailScreen
class _ExpenseHeroBanner extends StatelessWidget {
  final double sw, sh;
  final String name, amount, category, paidBy, roomId, expenseId, date;
  final Color iconColor, iconBg;
  final ExpenseModel? expense;
  final VoidCallback onDelete;

  const _ExpenseHeroBanner({
    required this.sw,
    required this.sh,
    required this.name,
    required this.amount,
    required this.category,
    required this.paidBy,
    required this.iconColor,
    required this.iconBg,
    required this.roomId,
    required this.expenseId,
    required this.date,
    this.expense,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        sw * 0.050,
        sh * 0.026,
        sw * 0.050,
        sh * 0.026,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPENSE DETAIL',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.022,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.4,
              color: SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.010),

          // Icon + name + category badge row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: sw * 0.130,
                height: sw * 0.130,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(sw * 0.030),
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.30),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  SEExpenseCard.categoryIcon(category),
                  color: iconColor,
                  size: sw * 0.056,
                ),
              ),
              SizedBox(width: sw * 0.028),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: sw * 0.060,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: SEColors.textPrimary,
                        height: 1.05,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: sh * 0.005),
                    Row(
                      children: [
                        Text(
                          amount,
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.046,
                            fontWeight: FontWeight.w700,
                            color: SEColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: sw * 0.018),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: sw * 0.018,
                            vertical: sh * 0.003,
                          ),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(sw * 0.014),
                            border: Border.all(
                              color: iconColor.withValues(alpha: 0.35),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.022,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: iconColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: sh * 0.004),
                    Text(
                      'Paid by $paidBy · $date',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.030,
                        color: SEColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: sh * 0.022),

          // Quick-action row (mirrors _HeroAction in RoomDetailScreen)
          Row(
            children: [
              _HeroAction(
                icon: Icons.edit_rounded,
                label: 'Edit',
                onTap: () => Get.toNamed(
                  AppRoutes.addExpense.replaceAll(':id', roomId),
                  arguments: {'editMode': true, 'expense': expense},
                ),
                sw: sw,
                sh: sh,
              ),
              SizedBox(width: sw * 0.022),
              _HeroAction(
                icon: Icons.share_rounded,
                label: 'Share',
                onTap: () {},
                sw: sw,
                sh: sh,
              ),
              SizedBox(width: sw * 0.022),
              _HeroAction(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                onTap: onDelete,
                sw: sw,
                sh: sh,
                danger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Quick action button inside hero banner — mirrors _HeroAction in RoomDetail
class _HeroAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double sw, sh;
  final bool danger;

  const _HeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.sw,
    required this.sh,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? SEColors.negative : SEColors.primaryLight;
    final bgColor = danger
        ? SEColors.negative.withValues(alpha: 0.10)
        : SEColors.primary.withValues(alpha: 0.10);
    final borderColor = danger
        ? SEColors.negative.withValues(alpha: 0.22)
        : SEColors.primary.withValues(alpha: 0.22);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.018,
            vertical: sh * 0.014,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(sw * 0.028),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: sw * 0.048, color: color),
              SizedBox(height: sh * 0.006),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.026,
                  fontWeight: FontWeight.w600,
                  color: danger ? SEColors.negative : SEColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section header row — identical to _SectionRow in RoomDetailScreen
class _SectionRow extends StatelessWidget {
  final String left, right;
  final double sw, sh;

  const _SectionRow({
    required this.left,
    required this.right,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          left,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.042,
            fontWeight: FontWeight.w700,
            color: SEColors.textPrimary,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.022,
            vertical: sh * 0.005,
          ),
          decoration: BoxDecoration(
            color: SEColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(sw * 0.022),
          ),
          child: Text(
            right,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.026,
              fontWeight: FontWeight.w600,
              color: SEColors.primaryLight,
            ),
          ),
        ),
      ],
    );
  }
}

/// Single row inside the details card
class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final double sw, sh;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.sw,
    required this.sh,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.042,
        vertical: sh * 0.018,
      ),
      child: Row(
        children: [
          Icon(icon, size: sw * 0.040, color: SEColors.primaryLight),
          SizedBox(width: sw * 0.022),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.034,
                color: SEColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.036,
              fontWeight: FontWeight.w600,
              color: valueColor ?? SEColors.textPrimary,
            ),
          ),
        ],
      ),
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
