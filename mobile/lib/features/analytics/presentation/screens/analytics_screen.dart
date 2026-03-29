import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/avatar_stack.dart';
import '../../../../shared/widgets/logo.dart';
import '../controllers/analytics_controller.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AnalyticsController>();
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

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
                  child: Obx(() {
                    if (ctrl.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(color: SEColors.primary),
                      );
                    }
                    final isPerson = ctrl.analyticsMode.value == 'person';
                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: sw * 0.048),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: sh * 0.008),

                          // Context label
                          Text(
                            'Analytics Overview',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.026,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.3,
                              color: SEColors.textMuted,
                            ),
                          ),
                          SizedBox(height: sh * 0.006),

                          // Headline
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${ctrl.roomName.value}\n',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.075,
                                    fontWeight: FontWeight.w700,
                                    color: SEColors.textPrimary,
                                    height: 1.05,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Insights.',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.075,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.primary,
                                    height: 1.05,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: sh * 0.018),

                          // Info pills
                          Wrap(
                            spacing: sw * 0.018,
                            runSpacing: sh * 0.008,
                            children: [
                              _InfoPill(Icons.calendar_today_rounded, ctrl.dateRange.value, sw, sh),
                              _InfoPill(Icons.schedule_rounded, ctrl.daysLabel.value, sw, sh),
                              _InfoPill(Icons.group_rounded, ctrl.peopleLabel.value, sw, sh),
                            ],
                          ),

                          SizedBox(height: sh * 0.022),

                          // ── Mode toggle ──────────────────────────────────
                          _ModeToggle(sw: sw, sh: sh, ctrl: ctrl),

                          SizedBox(height: sh * 0.016),

                          // ── Per-person chips (only in person mode) ───────
                          if (isPerson) ...[
                            _PersonChips(sw: sw, sh: sh, ctrl: ctrl),
                            SizedBox(height: sh * 0.018),
                          ],

                          // ── Stat cards ───────────────────────────────────
                          if (!isPerson)
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Total Cost',
                                    value: ctrl.formattedTotal,
                                    subtitleWidget: Text(
                                      'All expenses combined',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.026,
                                        color: SEColors.textMuted,
                                      ),
                                    ),
                                    sw: sw,
                                    sh: sh,
                                  ),
                                ),
                                SizedBox(width: sw * 0.024),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _openPersonSplit(ctrl),
                                    child: _StatCard(
                                      label: 'Per Person',
                                      value: ctrl.formattedPerPerson,
                                      subtitleWidget: ctrl.memberNames.isEmpty
                                          ? const SizedBox.shrink()
                                          : SEAvatarStack(names: ctrl.memberNames, sw: sw),
                                      sw: sw,
                                      sh: sh,
                                      tappable: true,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'They Paid',
                                    value: ctrl.formattedPersonPaid,
                                    subtitleWidget: Text(
                                      'Contributed to group',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.026,
                                        color: SEColors.textMuted,
                                      ),
                                    ),
                                    sw: sw,
                                    sh: sh,
                                  ),
                                ),
                                SizedBox(width: sw * 0.024),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Equal Share',
                                    value: ctrl.formattedPersonShare,
                                    subtitleWidget: Text(
                                      'Their fair portion',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.026,
                                        color: SEColors.textMuted,
                                      ),
                                    ),
                                    sw: sw,
                                    sh: sh,
                                  ),
                                ),
                              ],
                            ),

                          SizedBox(height: sh * 0.024),

                          // ── Top expense card ──────────────────────────────
                          _TopExpenseCard(
                            sw: sw,
                            sh: sh,
                            category: isPerson
                                ? ctrl.personTopCategory.value
                                : ctrl.topCategory.value,
                            percent: isPerson
                                ? ctrl.personTopCategoryPercent.value
                                : ctrl.topCategoryPercent.value,
                            icon: isPerson
                                ? ctrl.personTopCategoryIcon.value
                                : ctrl.topCategoryIcon.value,
                          ),

                          // ── "View expense detail" button in person mode ───
                          if (isPerson) ...[
                            SizedBox(height: sh * 0.016),
                            GestureDetector(
                              onTap: () => _openPersonSplit(ctrl),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: sh * 0.018),
                                decoration: BoxDecoration(
                                  color: SEColors.primary.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(sw * 0.036),
                                  border: Border.all(
                                    color: SEColors.primary.withValues(alpha: 0.30),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      color: SEColors.primaryLight,
                                      size: sw * 0.042,
                                    ),
                                    SizedBox(width: sw * 0.018),
                                    Text(
                                      'View Expense Detail',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.036,
                                        fontWeight: FontWeight.w600,
                                        color: SEColors.primaryLight,
                                      ),
                                    ),
                                    SizedBox(width: sw * 0.012),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: SEColors.primaryLight,
                                      size: sw * 0.038,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          SizedBox(height: sh * 0.030),

                          // ── Spending by Category ──────────────────────────
                          Text(
                            'Spending by Category',
                            style: TextStyle(
                              fontFamily: 'Playfair Display',
                              fontSize: sw * 0.048,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                              color: SEColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: sh * 0.018),
                          _PieCard(
                            sw: sw,
                            sh: sh,
                            items: isPerson
                                ? ctrl.personCategoryBreakdown
                                : ctrl.categoryBreakdown,
                          ),

                          SizedBox(height: sh * 0.030),

                          // ── Daily Spending Trend ──────────────────────────
                          Text(
                            'Daily Spending Trend',
                            style: TextStyle(
                              fontFamily: 'Playfair Display',
                              fontSize: sw * 0.048,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                              color: SEColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: sh * 0.018),
                          _BarCard(
                            sw: sw,
                            sh: sh,
                            values: isPerson
                                ? ctrl.personDailySpending
                                : ctrl.dailySpending,
                          ),

                          SizedBox(height: sh * 0.08),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openPersonSplit(AnalyticsController ctrl) {
    Get.toNamed(
      AppRoutes.personSplit.replaceAll(':id', ctrl.roomId),
      arguments: {
        'expenses':         ctrl.rawExpenses,
        'members':          ctrl.rawMembers,
        'roomName':         ctrl.roomName.value,
        'totalAmount':      ctrl.totalAmount.value,
        'selectedPersonId': ctrl.analyticsMode.value == 'person'
            ? ctrl.selectedPersonId.value
            : '',
      },
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final double sw, sh;
  const _TopBar({required this.sw, required this.sh});

  @override
  Widget build(BuildContext context) {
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
          GestureDetector(
            onTap: () {},
            child: Container(
              width: sw * 0.096,
              height: sw * 0.096,
              decoration: BoxDecoration(
                border: Border.all(color: SEColors.greyLight, width: 1.0),
                borderRadius: BorderRadius.circular(sw * 0.024),
              ),
              child: Icon(
                Icons.ios_share_rounded,
                color: SEColors.textSecondary,
                size: sw * 0.040,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final double sw, sh;
  final AnalyticsController ctrl;
  const _ModeToggle({required this.sw, required this.sh, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = ctrl.analyticsMode.value;
      return Container(
        padding: EdgeInsets.all(sw * 0.010),
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.030),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        child: Row(
          children: [
            _ToggleOption(
              label: 'Overall',
              selected: mode == 'overall',
              onTap: () => ctrl.setMode('overall'),
              sw: sw,
              sh: sh,
            ),
            SizedBox(width: sw * 0.008),
            _ToggleOption(
              label: 'Per Person',
              selected: mode == 'person',
              onTap: () => ctrl.setMode('person'),
              sw: sw,
              sh: sh,
            ),
          ],
        ),
      );
    });
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double sw, sh;
  const _ToggleOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: sh * 0.012),
          decoration: BoxDecoration(
            color: selected ? SEColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(sw * 0.022),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.034,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : SEColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonChips extends StatelessWidget {
  final double sw, sh;
  final AnalyticsController ctrl;
  const _PersonChips({required this.sw, required this.sh, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final members = ctrl.membersData;
      final selectedId = ctrl.selectedPersonId.value;
      return SizedBox(
        height: sh * 0.052,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: members.length,
          separatorBuilder: (_, __) => SizedBox(width: sw * 0.018),
          itemBuilder: (_, i) {
            final m = members[i];
            final selected = m.userId == selectedId;
            return GestureDetector(
              onTap: () => ctrl.selectPerson(m.userId),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(
                  horizontal: sw * 0.036,
                  vertical: sh * 0.010,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? SEColors.accent
                      : SEColors.surfaceDeep,
                  borderRadius: BorderRadius.circular(sw * 0.030),
                  border: Border.all(
                    color: selected
                        ? SEColors.accent
                        : SEColors.inputBorder,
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
    });
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final double sw, sh;
  const _InfoPill(this.icon, this.label, this.sw, this.sh);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.024, vertical: sh * 0.007),
      decoration: BoxDecoration(
        color: SEColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(sw * 0.030),
        border: Border.all(color: SEColors.primary.withValues(alpha: 0.20), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: sw * 0.032, color: SEColors.primaryLight),
          SizedBox(width: sw * 0.014),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.030,
              fontWeight: FontWeight.w600,
              color: SEColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Widget subtitleWidget;
  final double sw, sh;
  final bool tappable;
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitleWidget,
    required this.sw,
    required this.sh,
    this.tappable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.038, vertical: sh * 0.018),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.036),
        border: Border.all(
          color: tappable
              ? SEColors.primary.withValues(alpha: 0.35)
              : SEColors.inputBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.022,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: SEColors.textMuted,
                ),
              ),
              if (tappable) ...[
                const Spacer(),
                Icon(
                  Icons.open_in_new_rounded,
                  size: sw * 0.030,
                  color: SEColors.primary.withValues(alpha: 0.60),
                ),
              ],
            ],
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
          SizedBox(height: sh * 0.008),
          subtitleWidget,
        ],
      ),
    );
  }
}

class _TopExpenseCard extends StatelessWidget {
  final double sw, sh;
  final String category, percent;
  final IconData icon;
  const _TopExpenseCard({
    required this.sw,
    required this.sh,
    required this.category,
    required this.percent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sw * 0.050, vertical: sh * 0.026),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.044),
        border: Border.all(color: SEColors.primary.withValues(alpha: 0.30), width: 1.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOP EXPENSE',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.022,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: SEColors.textMuted,
                ),
              ),
              SizedBox(height: sh * 0.006),
              Text(
                category,
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.052,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: SEColors.textPrimary,
                ),
              ),
              SizedBox(height: sh * 0.005),
              Text(
                percent,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.030,
                  color: SEColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            width: sw * 0.14,
            height: sw * 0.14,
            decoration: BoxDecoration(
              color: SEColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: SEColors.primary.withValues(alpha: 0.24),
                width: 1.0,
              ),
            ),
            child: Icon(icon, size: sw * 0.065, color: SEColors.primaryLight),
          ),
        ],
      ),
    );
  }
}

class _PieCard extends StatelessWidget {
  final double sw, sh;
  final List<AnalyticsCategoryItem> items;
  const _PieCard({required this.sw, required this.sh, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        height: sh * 0.12,
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.044),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        alignment: Alignment.center,
        child: Text(
          'No expenses yet',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.034,
            color: SEColors.textMuted,
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.044),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      padding: EdgeInsets.all(sw * 0.044),
      child: Column(
        children: [
          SizedBox(
            height: sh * 0.26,
            child: PieChart(
              PieChartData(
                sectionsSpace: sw * 0.008,
                centerSpaceRadius: sw * 0.11,
                sections: items.map((d) {
                  return PieChartSectionData(
                    color: d.color,
                    value: d.percent,
                    radius: sw * 0.090,
                    showTitle: false,
                  );
                }).toList(),
              ),
            ),
          ),
          Divider(color: SEColors.divider, height: sh * 0.034, thickness: 1),
          ...items.map(
            (d) => Padding(
              padding: EdgeInsets.only(bottom: sh * 0.012),
              child: Row(
                children: [
                  Container(
                    width: sw * 0.028,
                    height: sw * 0.028,
                    decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
                  ),
                  SizedBox(width: sw * 0.026),
                  Text(
                    d.label,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.034,
                      color: SEColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    d.formattedAmount,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.034,
                      fontWeight: FontWeight.w700,
                      color: SEColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: sw * 0.018),
                  Text(
                    '${d.percent.round()}%',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.030,
                      color: SEColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarCard extends StatelessWidget {
  final double sw, sh;
  final List<double> values;
  const _BarCard({required this.sw, required this.sh, required this.values});

  @override
  Widget build(BuildContext context) {
    final maxY = values.isEmpty
        ? 100.0
        : (values.reduce((a, b) => a > b ? a : b) * 1.2).clamp(100.0, double.infinity);
    return Container(
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.044),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      padding: EdgeInsets.all(sw * 0.044),
      child: SizedBox(
        height: sh * 0.22,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (v) =>
                  FlLine(color: SEColors.divider, strokeWidth: 0.8),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (val, _) => Text(
                    'D${val.toInt() + 1}',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.022,
                      color: SEColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
            barGroups: List.generate(
              values.length,
              (i) => BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: values[i],
                    color: SEColors.primary.withValues(alpha: 0.75),
                    width: sw * 0.040,
                    borderRadius: BorderRadius.circular(sw * 0.010),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: SEColors.primary.withValues(alpha: 0.06),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
