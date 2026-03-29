import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/bottom_nav.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../controllers/rooms_controller.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen>
    with SingleTickerProviderStateMixin {
  late final String _roomId;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _roomId = Get.parameters['id'] ?? '';
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.55,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = Get.find<RoomsController>();
      if (_roomId.isNotEmpty && ctrl.currentRoom.value?.id != _roomId) {
        ctrl.fetchRoomDetail(_roomId);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final bool isTablet = sw > 600;
    final ctrl = Get.find<RoomsController>();

    return Scaffold(
      backgroundColor: SEColors.background,
      bottomNavigationBar: Obx(
        () => SEBottomNav(
          currentIndex: ctrl.navIndex.value,
          sw: sw,
          sh: sh,
          onTap: ctrl.onNavTap,
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

          // Accent glow — bottom right lime
          Positioned(
            bottom: -sh * 0.14,
            right: -sw * 0.22,
            child: Container(
              width: sw * 0.68,
              height: sw * 0.68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SEColors.accent.withValues(alpha: 0.07),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _TopBar(sw: sw, sh: sh),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? sw * 0.05 : sw * 0.048,
                    ),
                    child: Obx(() {
                      final room = ctrl.currentRoom.value;
                      final roomName = room?.name ?? 'Room';
                      final expenseCount =
                          room?.expenseCount ?? ctrl.expenses.length;
                      final memberCount = room?.members.length ?? 0;
                      final total = ctrl.expenses
                          .fold(0.0, (sum, e) => sum + e.amount);
                      final formattedTotal =
                          '₹${total.toStringAsFixed(0)}';
                      final createdAt = room?.createdAt;
                      final dateFmt = DateFormat('MMM d, yyyy');
                      final dateLabel = createdAt != null
                          ? 'Since ${dateFmt.format(createdAt)}'
                          : '';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: sh * 0.010),

                          // Headline
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Your trip\nreport is ',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.076,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.textPrimary,
                                    height: 1.08,
                                  ),
                                ),
                                TextSpan(
                                  text: 'ready.',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.076,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.accent,
                                    height: 1.08,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: sh * 0.010),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: sw * 0.034,
                                color: SEColors.textSecondary,
                                height: 1.5,
                              ),
                              children: [
                                const TextSpan(text: 'Expense report for '),
                                TextSpan(
                                  text: roomName,
                                  style: TextStyle(
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                    color: SEColors.textPrimary,
                                  ),
                                ),
                                const TextSpan(
                                    text: ' is ready to download.'),
                              ],
                            ),
                          ),

                          SizedBox(height: sh * 0.024),

                          // Info chips
                          Wrap(
                            spacing: sw * 0.022,
                            runSpacing: sh * 0.010,
                            children: [
                              _InfoChip(
                                Icons.receipt_long_rounded,
                                '$expenseCount expense${expenseCount == 1 ? '' : 's'}',
                                sw,
                                sh,
                              ),
                              _InfoChip(
                                Icons.group_rounded,
                                '$memberCount member${memberCount == 1 ? '' : 's'}',
                                sw,
                                sh,
                              ),
                              _InfoChip(
                                Icons.currency_rupee_rounded,
                                formattedTotal,
                                sw,
                                sh,
                              ),
                            ],
                          ),

                          SizedBox(height: sh * 0.028),

                          // Download CTA
                          Obx(() => SEPrimaryButton(
                                label: 'Download PDF Report',
                                onTap: _roomId.isNotEmpty
                                    ? () => ctrl.downloadPdf(_roomId)
                                    : () {},
                                sw: sw,
                                sh: sh,
                                icon: Icons.download_rounded,
                                isLoading: ctrl.isExportingPdf.value,
                                accent: true,
                              )),

                          SizedBox(height: sh * 0.030),

                          // Preview card
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(sw * 0.048),
                                decoration: BoxDecoration(
                                  color: SEColors.surfaceDeep,
                                  borderRadius:
                                      BorderRadius.circular(sw * 0.044),
                                  border: Border.all(
                                    color: SEColors.inputBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Report header
                                    Row(
                                      children: [
                                        Container(
                                          width: sw * 0.10,
                                          height: sw * 0.10,
                                          decoration: BoxDecoration(
                                            color: SEColors.primary
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(
                                                    sw * 0.022),
                                            border: Border.all(
                                              color: SEColors.primary
                                                  .withValues(alpha: 0.24),
                                              width: 1.0,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.description_outlined,
                                            size: sw * 0.048,
                                            color: SEColors.primaryLight,
                                          ),
                                        ),
                                        SizedBox(width: sw * 0.028),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'SplitEase Report',
                                              style: TextStyle(
                                                fontFamily: 'DM Sans',
                                                fontSize: sw * 0.028,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.8,
                                                color: SEColors.textMuted,
                                              ),
                                            ),
                                            Text(
                                              roomName,
                                              style: TextStyle(
                                                fontFamily: 'Playfair Display',
                                                fontStyle: FontStyle.italic,
                                                fontSize: sw * 0.042,
                                                fontWeight: FontWeight.w700,
                                                color: SEColors.textPrimary,
                                              ),
                                            ),
                                            if (dateLabel.isNotEmpty)
                                              Text(
                                                dateLabel,
                                                style: TextStyle(
                                                  fontFamily: 'DM Sans',
                                                  fontSize: sw * 0.030,
                                                  color: SEColors.textSecondary,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: sh * 0.022),

                                    // Thumbnail strip — decorative bars
                                    Container(
                                      height: sh * 0.165,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: SEColors.surface,
                                        borderRadius: BorderRadius.circular(
                                            sw * 0.026),
                                        border: Border.all(
                                          color: SEColors.inputBorder,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: CustomPaint(
                                              painter: _PreviewBarsPainter(
                                                  sw: sw),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: sh * 0.014,
                                            left: sw * 0.040,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  roomName,
                                                  style: TextStyle(
                                                    fontFamily: 'DM Sans',
                                                    fontSize: sw * 0.034,
                                                    fontWeight: FontWeight.w600,
                                                    color: SEColors.textPrimary,
                                                  ),
                                                ),
                                                if (dateLabel.isNotEmpty)
                                                  Text(
                                                    dateLabel,
                                                    style: TextStyle(
                                                      fontFamily: 'DM Sans',
                                                      fontSize: sw * 0.026,
                                                      color: SEColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: sh * 0.020),

                                    // Total spend row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'TOTAL SPEND',
                                              style: TextStyle(
                                                fontFamily: 'DM Sans',
                                                fontSize: sw * 0.024,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 1.2,
                                                color: SEColors.textMuted,
                                              ),
                                            ),
                                            Text(
                                              formattedTotal,
                                              style: TextStyle(
                                                fontFamily: 'Playfair Display',
                                                fontSize: sw * 0.056,
                                                fontWeight: FontWeight.w700,
                                                color: SEColors.textPrimary,
                                                letterSpacing: -0.8,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: sw * 0.032,
                                            vertical: sh * 0.012,
                                          ),
                                          decoration: BoxDecoration(
                                            color: SEColors.primary
                                                .withValues(alpha: 0.10),
                                            borderRadius: BorderRadius.circular(
                                                sw * 0.022),
                                            border: Border.all(
                                              color: SEColors.primary
                                                  .withValues(alpha: 0.24),
                                              width: 1.0,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.share_outlined,
                                                size: sw * 0.038,
                                                color: SEColors.primaryLight,
                                              ),
                                              SizedBox(width: sw * 0.014),
                                              Text(
                                                'Share',
                                                style: TextStyle(
                                                  fontFamily: 'DM Sans',
                                                  fontSize: sw * 0.032,
                                                  fontWeight: FontWeight.w600,
                                                  color: SEColors.primaryLight,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Pulsing "EXPORT READY" badge
                              Positioned(
                                top: sh * 0.016,
                                right: sw * 0.036,
                                child: AnimatedBuilder(
                                  animation: _pulseAnim,
                                  builder: (_, __) => Opacity(
                                    opacity: _pulseAnim.value,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: sw * 0.026,
                                        vertical: sh * 0.007,
                                      ),
                                      decoration: BoxDecoration(
                                        color: SEColors.positive
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(
                                            sw * 0.016),
                                        border: Border.all(
                                          color: SEColors.positive
                                              .withValues(alpha: 0.30),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Text(
                                        'EXPORT READY',
                                        style: TextStyle(
                                          fontFamily: 'DM Sans',
                                          fontSize: sw * 0.022,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: SEColors.positive,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: sh * 0.06),
                        ],
                      );
                    }),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final double sw, sh;

  const _InfoChip(this.icon, this.label, this.sw, this.sh);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.028,
        vertical: sh * 0.009,
      ),
      decoration: BoxDecoration(
        color: SEColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(sw * 0.030),
        border: Border.all(
          color: SEColors.primary.withValues(alpha: 0.20),
          width: 1.0,
        ),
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

/// Decorative expense bars rendered in the PDF preview thumbnail
class _PreviewBarsPainter extends CustomPainter {
  final double sw;
  const _PreviewBarsPainter({required this.sw});

  static const _data = [0.4, 0.7, 0.55, 0.9, 0.35, 0.65, 0.5, 0.8];
  static const _colors = [
    Color(0xFFEF9F27),
    Color(0xFF6C63FF),
    Color(0xFF378ADD),
    Color(0xFFD85A30),
    Color(0xFF4ADE80),
    Color(0xFFD4537E),
    Color(0xFF5DCAA5),
    Color(0xFF8F88FF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final count = _data.length;
    final gap = size.width * 0.025;
    final barW = (size.width - gap * (count + 1)) / count;
    final maxH = size.height * 0.55;
    final baseY = size.height * 0.72;

    for (int i = 0; i < count; i++) {
      final x = gap + i * (barW + gap);
      final h = maxH * _data[i];
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: 0.55)
        ..style = PaintingStyle.fill;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, baseY - h, barW, h),
        Radius.circular(barW * 0.3),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_PreviewBarsPainter old) => false;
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
