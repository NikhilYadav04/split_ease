import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final RoomsController _ctrl;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _ctrl = Get.find<RoomsController>();
    // Refresh stats — no-op if cached, network fetch otherwise
    _ctrl.fetchUserStats();
    if (_ctrl.rooms.isEmpty) _ctrl.fetchRooms();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final ctrl = _ctrl;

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
                    padding: EdgeInsets.symmetric(horizontal: sw * 0.06),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: sh * 0.04),

                        // Avatar + name loaded from stored user snapshot
                        FutureBuilder<Map<String, dynamic>?>(
                          future: AuthService.instance.getUser(),
                          builder: (context, snapshot) {
                            final user = snapshot.data;
                            final name = user?['name'] as String? ?? '';
                            final email = user?['email'] as String? ?? '';
                            final initial = name.isNotEmpty
                                ? name[0].toUpperCase()
                                : '?';

                            return Column(
                              children: [
                                Container(
                                  width: sw * 0.24,
                                  height: sw * 0.24,
                                  decoration: BoxDecoration(
                                    color: SEColors.primary
                                        .withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: SEColors.primary
                                          .withValues(alpha: 0.25),
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontFamily: 'Playfair Display',
                                      fontStyle: FontStyle.italic,
                                      fontSize: sw * 0.095,
                                      fontWeight: FontWeight.w700,
                                      color: SEColors.primaryLight,
                                    ),
                                  ),
                                ),
                                SizedBox(height: sh * 0.022),
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontStyle: FontStyle.italic,
                                    fontSize: sw * 0.072,
                                    fontWeight: FontWeight.w700,
                                    color: SEColors.textPrimary,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: sh * 0.006),
                                Text(
                                  email,
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.036,
                                    fontWeight: FontWeight.w400,
                                    color: SEColors.textSecondary,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        SizedBox(height: sh * 0.04),

                        // Stats row — reads from controller cache, no extra API call
                        Obx(() => _StatsRow(
                          sw: sw,
                          sh: sh,
                          roomCount: ctrl.rooms.length,
                          settledCount: ctrl.settledCount.value,
                          pendingCount: ctrl.pendingCount.value,
                        )),

                        SizedBox(height: sh * 0.048),

                        // Menu items
                        _MenuItem(
                          icon: Icons.notifications_none_rounded,
                          label: 'Notifications',
                          sw: sw,
                          sh: sh,
                          onTap: () {},
                        ),
                        SizedBox(height: sh * 0.012),
                        _MenuItem(
                          icon: Icons.shield_outlined,
                          label: 'Privacy & Security',
                          sw: sw,
                          sh: sh,
                          onTap: () {},
                        ),
                        SizedBox(height: sh * 0.012),
                        _MenuItem(
                          icon: Icons.help_outline_rounded,
                          label: 'Help & Support',
                          sw: sw,
                          sh: sh,
                          onTap: () {},
                        ),

                        SizedBox(height: sh * 0.036),
                        Divider(color: SEColors.divider, thickness: 1),
                        SizedBox(height: sh * 0.028),

                        // Sign out
                        SEPrimaryButton(
                          label: 'Sign Out',
                          onTap: () async {
                            await AuthService.instance.clearAll();
                            Get.offAllNamed(AppRoutes.login);
                          },
                          sw: sw,
                          sh: sh,
                          outlined: true,
                          icon: Icons.logout_rounded,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final double sw, sh;
  final int roomCount;
  final int settledCount;
  final int pendingCount;
  const _StatsRow({
    required this.sw,
    required this.sh,
    required this.roomCount,
    required this.settledCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(label: 'Rooms', value: '$roomCount', sw: sw, sh: sh),
        SizedBox(width: sw * 0.030),
        _StatTile(label: 'Settled', value: '$settledCount', sw: sw, sh: sh, accent: true),
        SizedBox(width: sw * 0.030),
        _StatTile(label: 'Pending', value: '$pendingCount', sw: sw, sh: sh, warn: true),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final double sw, sh;
  final bool accent;
  final bool warn;

  const _StatTile({
    required this.label,
    required this.value,
    required this.sw,
    required this.sh,
    this.accent = false,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color valColor = warn
        ? SEColors.negative
        : accent
        ? SEColors.positive
        : SEColors.textPrimary;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: sh * 0.018),
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.030),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Playfair Display',
                fontSize: sw * 0.058,
                fontWeight: FontWeight.w700,
                color: valColor,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: sh * 0.004),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.028,
                fontWeight: FontWeight.w500,
                color: SEColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final double sw, sh;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.sw,
    required this.sh,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sw * 0.042,
          vertical: sh * 0.018,
        ),
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.030),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        child: Row(
          children: [
            Container(
              width: sw * 0.092,
              height: sw * 0.092,
              decoration: BoxDecoration(
                color: SEColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(sw * 0.022),
              ),
              child: Icon(icon, size: sw * 0.044, color: SEColors.primaryLight),
            ),
            SizedBox(width: sw * 0.034),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.038,
                  fontWeight: FontWeight.w500,
                  color: SEColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: sw * 0.044,
              color: SEColors.textMuted,
            ),
          ],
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
