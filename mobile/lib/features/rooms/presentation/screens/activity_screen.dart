import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/expense_card.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/models/activity_item_model.dart';
import '../controllers/rooms_controller.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<RoomsController>().fetchActivity();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ActivityItemModel> _filterItems(List<ActivityItemModel> items) {
    if (_searchQuery.isEmpty) return items;
    return items
        .where((item) => item.name.toLowerCase().contains(_searchQuery))
        .toList();
  }

  List<Map<String, dynamic>> _groupItems(List<ActivityItemModel> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekStart = today.subtract(const Duration(days: 7));

    final groups = <String, List<ActivityItemModel>>{};
    for (final item in items) {
      final d = DateTime(
          item.timestamp.year, item.timestamp.month, item.timestamp.day);
      final String label;
      if (!d.isBefore(today)) {
        label = 'Today';
      } else if (!d.isBefore(yesterday)) {
        label = 'Yesterday';
      } else if (d.isAfter(weekStart)) {
        label = 'Earlier this week';
      } else {
        label = 'Earlier';
      }
      groups.putIfAbsent(label, () => []).add(item);
    }

    return ['Today', 'Yesterday', 'Earlier this week', 'Earlier']
        .where((g) => groups.containsKey(g))
        .map((g) => {'group': g, 'items': groups[g]!})
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final ctrl = Get.find<RoomsController>();

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              children: [
                _TopBar(sw: sw, sh: sh),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: sw * 0.048),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: sh * 0.010),

                        // Headline
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Activity',
                                style: TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: sw * 0.082,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  color: SEColors.textPrimary,
                                  height: 1.05,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: sh * 0.004),
                        Text(
                          'All your recent expense activity',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.034,
                            fontWeight: FontWeight.w400,
                            color: SEColors.textSecondary,
                          ),
                        ),

                        SizedBox(height: sh * 0.022),

                        // Search bar
                        _SearchBar(
                          controller: _searchCtrl,
                          sw: sw,
                          sh: sh,
                          onChanged: (v) =>
                              setState(() => _searchQuery = v.toLowerCase()),
                          onClear: () => setState(() {
                            _searchCtrl.clear();
                            _searchQuery = '';
                          }),
                          hasQuery: _searchQuery.isNotEmpty,
                        ),

                        // Content
                        Obx(() {
                          if (ctrl.isLoadingActivity.value) {
                            return Padding(
                              padding: EdgeInsets.only(top: sh * 0.10),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          if (ctrl.activityItems.isEmpty) {
                            return SEEmptyState(
                              icon: Icons.receipt_long_rounded,
                              title: 'No Activity Yet',
                              subtitle:
                                  'Your expense history will appear here',
                              sw: sw,
                              sh: sh,
                            );
                          }
                          final filtered =
                              _filterItems(ctrl.activityItems.toList());
                          if (filtered.isEmpty && _searchQuery.isNotEmpty) {
                            return SEEmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No Results',
                              subtitle: 'Nothing matches "$_searchQuery"',
                              sw: sw,
                              sh: sh,
                            );
                          }
                          final grouped = _groupItems(filtered);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final group in grouped) ...[
                                SizedBox(height: sh * 0.028),
                                Row(
                                  children: [
                                    Text(
                                      (group['group'] as String).toUpperCase(),
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.024,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.4,
                                        color: SEColors.primary,
                                      ),
                                    ),
                                    SizedBox(width: sw * 0.020),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: SEColors.primary
                                            .withValues(alpha: 0.15),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: sh * 0.014),
                                for (final item
                                    in group['items'] as List<ActivityItemModel>)
                                  _TransactionRow(
                                    item: item,
                                    sw: sw,
                                    sh: sh,
                                  ),
                              ],
                            ],
                          );
                        }),

                        SizedBox(height: sh * 0.10),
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
  const _TopBar({required this.sw, required this.sh});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.048,
        vertical: sh * 0.016,
      ),
      child: Row(
        children: [
          if (canPop)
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
            )
          else
            SizedBox(width: sw * 0.096),
          const Spacer(),
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
          const Spacer(),
          SEUserAvatar(sw: sw),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final double sw, sh;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool hasQuery;

  const _SearchBar({
    required this.controller,
    required this.sw,
    required this.sh,
    required this.onChanged,
    required this.onClear,
    required this.hasQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: sh * 0.060,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.030),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Row(
        children: [
          SizedBox(width: sw * 0.040),
          Icon(
            Icons.search_rounded,
            size: sw * 0.042,
            color: SEColors.textMuted,
          ),
          SizedBox(width: sw * 0.026),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.036,
                color: SEColors.textPrimary,
              ),
              cursorColor: SEColors.primary,
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                hintStyle: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.036,
                  color: SEColors.textMuted,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onChanged: onChanged,
            ),
          ),
          if (hasQuery)
            GestureDetector(
              onTap: onClear,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: sw * 0.030),
                child: Icon(
                  Icons.close_rounded,
                  size: sw * 0.038,
                  color: SEColors.textMuted,
                ),
              ),
            )
          else
            SizedBox(width: sw * 0.030),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final ActivityItemModel item;
  final double sw, sh;

  const _TransactionRow({
    required this.item,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    final category = item.category;
    final iconBg = SEExpenseCard.iconBgColor(category);
    final iconClr = SEExpenseCard.iconFgColor(category);

    return Container(
      padding: EdgeInsets.symmetric(vertical: sh * 0.014),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: SEColors.divider, width: 0.8)),
      ),
      child: Row(
        children: [
          // Category icon
          Container(
            width: sw * 0.114,
            height: sw * 0.114,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(sw * 0.026),
              border: Border.all(
                color: iconClr.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            child: Icon(
              SEExpenseCard.categoryIcon(category),
              color: iconClr,
              size: sw * 0.048,
            ),
          ),
          SizedBox(width: sw * 0.034),

          // Name + subtitle
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.038,
                    fontWeight: FontWeight.w600,
                    color: SEColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sh * 0.003),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.030,
                    color: SEColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Amount
          Text(
            item.displayAmount,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: sw * 0.040,
              fontWeight: FontWeight.w700,
              color: item.isPositive ? SEColors.positive : SEColors.negative,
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
