import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/balance_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/settlement_row.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/models/settlement_model.dart';
import '../controllers/balances_controller.dart';

class BalanceScreen extends StatefulWidget {
  const BalanceScreen({super.key});

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  late final BalancesController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<BalancesController>();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  void _confirmSettle(SettlementModel s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SEColors.surfaceDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Confirm Settlement',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
            color: SEColors.textPrimary,
          ),
        ),
        content: Text(
          'Mark ${s.formattedAmount} from ${s.fromName} → ${s.toName} as settled?',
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
              style: TextStyle(fontFamily: 'DM Sans', color: SEColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _ctrl.markSettled(s);
            },
            child: const Text(
              'Settle',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w700,
                color: SEColors.positive,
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
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? sw * 0.05 : sw * 0.048,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: sh * 0.018),

                        // Context label — room name
                        Text(
                          _ctrl.roomName.isNotEmpty
                              ? _ctrl.roomName.toUpperCase()
                              : 'BALANCES',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.028,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                            color: SEColors.textMuted,
                          ),
                        ),
                        SizedBox(height: sh * 0.004),

                        // Screen headline
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Balance\n',
                                style: TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: sw * 0.078,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  color: SEColors.textPrimary,
                                  height: 1.05,
                                ),
                              ),
                              TextSpan(
                                text: 'Overview',
                                style: TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: sw * 0.078,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  color: SEColors.primary,
                                  height: 1.05,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: sh * 0.028),

                        // ── Net balance card ──────────────────────────────
                        Obx(() => _NetBalanceCard(
                          sw: sw,
                          sh: sh,
                          net: _ctrl.myNet.value,
                          isLoading: _ctrl.isLoading.value,
                        )),

                        SizedBox(height: sh * 0.036),

                        // ── Member balances ───────────────────────────────
                        _SectionLabel(label: 'Member Balances', sw: sw),
                        SizedBox(height: sh * 0.014),
                        Obx(() {
                          if (_ctrl.isLoading.value) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final list = _ctrl.balances;
                          if (list.isEmpty) {
                            return SEEmptyState(
                              icon: Icons.people_outline_rounded,
                              title: 'No Balances Yet',
                              subtitle: 'Add expenses to see member balances',
                              sw: sw,
                              sh: sh,
                            );
                          }
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                SizedBox(height: sh * 0.012),
                            itemBuilder: (_, i) {
                              final b = list[i];
                              return SEBalanceCard(
                                name: b.name,
                                amount: b.formattedNet,
                                owesYou: b.owesYou,
                                net: b.net,
                                sw: sw,
                                sh: sh,
                              );
                            },
                          );
                        }),

                        SizedBox(height: sh * 0.036),

                        // ── Settlements ───────────────────────────────────
                        Row(
                          children: [
                            _SectionLabel(
                              label: 'Suggested Settlements',
                              sw: sw,
                            ),
                            const Spacer(),
                            Obx(() {
                              if (!_ctrl.simplificationHelps) {
                                return const SizedBox.shrink();
                              }
                              return _SimplifyToggle(
                                isSimplified: _ctrl.isSimplified.value,
                                simplifiedCount:
                                    _ctrl.simplifiedSettlements.length,
                                originalCount: _ctrl.settlements.length,
                                onToggle: _ctrl.toggleSimplified,
                                sw: sw,
                              );
                            }),
                          ],
                        ),

                        // Savings badge
                        Obx(() {
                          if (!_ctrl.simplificationHelps ||
                              !_ctrl.isSimplified.value) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(top: sh * 0.008),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: sw * 0.030,
                                  color: SEColors.positive,
                                ),
                                SizedBox(width: sw * 0.014),
                                Text(
                                  'Saves ${_ctrl.savedCount} '
                                  '${_ctrl.savedCount == 1 ? 'transaction' : 'transactions'}',
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.030,
                                    fontWeight: FontWeight.w600,
                                    color: SEColors.positive,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        SizedBox(height: sh * 0.014),

                        Obx(() {
                          if (_ctrl.isLoading.value) {
                            return const SizedBox.shrink();
                          }
                          final list = _ctrl.displayedSettlements;
                          if (list.isEmpty) {
                            return SEEmptyState(
                              icon: Icons.handshake_rounded,
                              title: 'All Settled Up',
                              subtitle:
                                  'No pending settlements in this room',
                              sw: sw,
                              sh: sh,
                            );
                          }
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                SizedBox(height: sh * 0.014),
                            itemBuilder: (_, i) {
                              final s = list[i];
                              return Obx(() => SESettlementRow(
                                fromName: s.fromName,
                                toName: s.toName,
                                description:
                                    '${s.fromName} owes ${s.toName}',
                                amount: s.formattedAmount,
                                isSettled: _ctrl.isSettled(s),
                                onMarkSettled: () => _confirmSettle(s),
                                sw: sw,
                                sh: sh,
                              ));
                            },
                          );
                        }),

                        SizedBox(height: sh * 0.12),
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

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final double sw, sh;
  const _TopBar({required this.sw, required this.sh});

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
          SEUserAvatar(sw: sw),
        ],
      ),
    );
  }
}

class _NetBalanceCard extends StatelessWidget {
  final double sw, sh;
  final double? net;
  final bool isLoading;

  const _NetBalanceCard({
    required this.sw,
    required this.sh,
    required this.net,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final bool positive = (net ?? 0) >= 0;
    final color = positive ? SEColors.positive : SEColors.negative;
    final prefix = positive ? '+' : '-';
    final absAmount = net != null
        ? '₹${net!.abs().toStringAsFixed(0)}'
        : '₹0';
    final label = positive
        ? 'People owe you more than you owe'
        : 'You owe more than people owe you';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.050,
        vertical: sh * 0.028,
      ),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.044),
        border: Border.all(
          color: SEColors.primary.withValues(alpha: 0.20),
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Net Balance',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.030,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    color: SEColors.textSecondary,
                  ),
                ),
                SizedBox(height: sh * 0.008),
                isLoading
                    ? Container(
                        width: sw * 0.30,
                        height: sh * 0.040,
                        decoration: BoxDecoration(
                          color: SEColors.surface,
                          borderRadius: BorderRadius.circular(sw * 0.02),
                        ),
                      )
                    : Text(
                        '$prefix$absAmount',
                        style: TextStyle(
                          fontFamily: 'Playfair Display',
                          fontSize: sw * 0.072,
                          fontWeight: FontWeight.w700,
                          color: color,
                          letterSpacing: -1.0,
                        ),
                      ),
                SizedBox(height: sh * 0.010),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: sw * 0.022,
                    vertical: sh * 0.005,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(sw * 0.014),
                  ),
                  child: Text(
                    isLoading ? 'Loading...' : label,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.026,
                      fontWeight: FontWeight.w500,
                      color: isLoading ? SEColors.textMuted : color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          CustomPaint(
            size: Size(sw * 0.14, sw * 0.14),
            painter: _CoinStackPainter(color: SEColors.primary),
          ),
        ],
      ),
    );
  }
}

class _CoinStackPainter extends CustomPainter {
  final Color color;
  const _CoinStackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final r = size.width * 0.38;
    final cx = size.width / 2;

    for (int i = 2; i >= 0; i--) {
      final cy = size.height * 0.30 + i * size.height * 0.18;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 0.55),
        paint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 0.55),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_CoinStackPainter old) => old.color != color;
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final double sw;
  const _SectionLabel({required this.label, required this.sw});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: sw * 0.044,
        fontWeight: FontWeight.w700,
        color: SEColors.textPrimary,
      ),
    );
  }
}

class _SimplifyToggle extends StatelessWidget {
  final bool isSimplified;
  final int simplifiedCount;
  final int originalCount;
  final VoidCallback onToggle;
  final double sw;

  const _SimplifyToggle({
    required this.isSimplified,
    required this.simplifiedCount,
    required this.originalCount,
    required this.onToggle,
    required this.sw,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        decoration: BoxDecoration(
          color: SEColors.surface,
          borderRadius: BorderRadius.circular(sw * 0.020),
          border: Border.all(color: SEColors.inputBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Tab(
              label: 'Simplified',
              count: simplifiedCount,
              active: isSimplified,
              sw: sw,
            ),
            _Tab(
              label: 'Original',
              count: originalCount,
              active: !isSimplified,
              sw: sw,
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final double sw;

  const _Tab({
    required this.label,
    required this.count,
    required this.active,
    required this.sw,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.028,
        vertical: sw * 0.014,
      ),
      decoration: BoxDecoration(
        color: active ? SEColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(sw * 0.018),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.028,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : SEColors.textMuted,
            ),
          ),
          SizedBox(width: sw * 0.010),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: sw * 0.014,
              vertical: sw * 0.004,
            ),
            decoration: BoxDecoration(
              color: active
                  ? Colors.white.withValues(alpha: 0.20)
                  : SEColors.inputBorder,
              borderRadius: BorderRadius.circular(sw * 0.010),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.024,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : SEColors.textMuted,
              ),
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
