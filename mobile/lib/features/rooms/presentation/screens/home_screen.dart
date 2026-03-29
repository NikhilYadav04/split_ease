import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/room_card.dart';
import '../../../../shared/widgets/shimmer_card.dart';
import '../../../rooms/data/models/room_model.dart';
import '../controllers/rooms_controller.dart';

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning,';
  if (h < 17) return 'Good afternoon,';
  return 'Good evening,';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = '';
  String _userInitial = '';

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _loadUser();
    // Fetch rooms after first frame so the controller is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<RoomsController>().fetchRooms();
    });
  }

  Future<void> _loadUser() async {
    final user = await AuthService.instance.getUser();
    if (!mounted) return;
    setState(() {
      _userName = user?['name'] as String? ?? '';
      _userInitial =
          _userName.isNotEmpty ? _userName[0].toUpperCase() : '?';
    });
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final bool isTablet = sw > 600;
    final ctrl = Get.find<RoomsController>();

    return Scaffold(
      backgroundColor: SEColors.background,
      floatingActionButton: _FAB(sw: sw),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              children: [
                _TopBar(sw: sw, sh: sh, userInitial: _userInitial),
                Expanded(
                  child: RefreshIndicator(
                    color: SEColors.primary,
                    backgroundColor: SEColors.surface,
                    onRefresh: () => ctrl.fetchRooms(force: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? sw * 0.05 : sw * 0.048,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: sh * 0.018),
                          Obx(
                          () => _GreetingCard(
                            sw: sw,
                            sh: sh,
                            userName: _userName,
                            roomCount: ctrl.rooms.length,
                          ),
                        ),
                        SizedBox(height: sh * 0.022),
                        Obx(
                          () => _SummaryRow(
                            sw: sw,
                            sh: sh,
                            roomCount: ctrl.rooms.length,
                            totalExpenses: ctrl.rooms
                                .fold(0, (sum, r) => sum + r.expenseCount),
                            pendingCount: ctrl.pendingCount.value,
                          ),
                        ),
                        SizedBox(height: sh * 0.030),
                        _SectionHeader(sw: sw, sh: sh),
                        SizedBox(height: sh * 0.016),
                        Obx(
                          () => _RoomList(
                            sw: sw,
                            sh: sh,
                            isTablet: isTablet,
                            rooms: ctrl.rooms.toList(),
                            isLoading: ctrl.isLoadingRooms.value,
                          ),
                        ),
                        SizedBox(height: sh * 0.12),
                      ],
                    ),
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
  final String userInitial;
  const _TopBar({required this.sw, required this.sh, required this.userInitial});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.048,
        vertical: sh * 0.016,
      ),
      child: Row(
        children: [
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
          const Spacer(),
          Container(
            width: sw * 0.096,
            height: sw * 0.096,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: SEColors.primary.withValues(alpha: 0.40),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: const BoxDecoration(
                color: SEColors.surfaceDeep,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                userInitial,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.034,
                  fontWeight: FontWeight.w700,
                  color: SEColors.primaryLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final double sw, sh;
  final String userName;
  final int roomCount;
  const _GreetingCard({
    required this.sw,
    required this.sh,
    required this.userName,
    required this.roomCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.052,
        vertical: sh * 0.028,
      ),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.048),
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
                  _greeting(),
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.030,
                    fontWeight: FontWeight.w400,
                    color: SEColors.textSecondary,
                  ),
                ),
                SizedBox(height: sh * 0.004),
                Text(
                  userName.isNotEmpty ? '$userName.' : '...',
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: sw * 0.068,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: SEColors.textPrimary,
                    height: 1.0,
                  ),
                ),
                SizedBox(height: sh * 0.014),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: sw * 0.026,
                    vertical: sh * 0.006,
                  ),
                  decoration: BoxDecoration(
                    color: SEColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(sw * 0.030),
                    border: Border.all(
                      color: SEColors.accent.withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: sw * 0.028,
                        color: SEColors.accent,
                      ),
                      SizedBox(width: sw * 0.014),
                      Text(
                        roomCount == 0
                            ? 'No active rooms'
                            : '$roomCount active ${roomCount == 1 ? 'room' : 'rooms'}',
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: sw * 0.028,
                          fontWeight: FontWeight.w700,
                          color: SEColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: sw * 0.028),
          CustomPaint(
            size: Size(sw * 0.14, sw * 0.14),
            painter: _CoinMarkPainter(color: SEColors.primary),
          ),
        ],
      ),
    );
  }
}

class _CoinMarkPainter extends CustomPainter {
  final Color color;
  const _CoinMarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(Offset(cx, cy), r, fill);
    canvas.drawCircle(Offset(cx, cy), r, stroke);
    canvas.drawCircle(Offset(cx, cy), r * 0.68, stroke);

    final tp = TextPainter(
      text: TextSpan(
        text: '₹',
        style: TextStyle(
          fontSize: r * 0.90,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 0.55),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_CoinMarkPainter old) => old.color != color;
}

class _SummaryRow extends StatelessWidget {
  final double sw, sh;
  final int roomCount;
  final int totalExpenses;
  final int pendingCount;
  const _SummaryRow({
    required this.sw,
    required this.sh,
    required this.roomCount,
    required this.totalExpenses,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: 'Rooms',
            value: '$roomCount',
            icon: Icons.grid_view_rounded,
            accentColor: SEColors.primary,
            sw: sw,
            sh: sh,
          ),
        ),
        SizedBox(width: sw * 0.022),
        Expanded(
          child: _MiniStat(
            label: 'Expenses',
            value: '$totalExpenses',
            icon: Icons.receipt_rounded,
            accentColor: SEColors.positive,
            sw: sw,
            sh: sh,
          ),
        ),
        SizedBox(width: sw * 0.022),
        Expanded(
          child: _MiniStat(
            label: 'Pending',
            value: '$pendingCount',
            icon: Icons.pending_actions_rounded,
            accentColor: SEColors.negative,
            sw: sw,
            sh: sh,
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final double sw, sh;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.036),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: sh * 0.004, color: accentColor),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: sh * 0.016,
              horizontal: sw * 0.016,
            ),
            child: Column(
              children: [
                Container(
                  width: sw * 0.086,
                  height: sw * 0.086,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: sw * 0.042, color: accentColor),
                ),
                SizedBox(height: sh * 0.006),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: sw * 0.034,
                    fontWeight: FontWeight.w700,
                    color: SEColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sh * 0.002),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.024,
                    color: SEColors.textMuted,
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

class _SectionHeader extends StatelessWidget {
  final double sw, sh;
  const _SectionHeader({required this.sw, required this.sh});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Active Rooms',
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: sw * 0.050,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
            color: SEColors.textPrimary,
          ),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.createRoom),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: sw * 0.026,
                  vertical: sh * 0.008,
                ),
                decoration: BoxDecoration(
                  color: SEColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(sw * 0.022),
                  border: Border.all(
                    color: SEColors.accent.withValues(alpha: 0.35),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add_rounded,
                      size: sw * 0.030,
                      color: SEColors.accent,
                    ),
                    SizedBox(width: sw * 0.008),
                    Text(
                      'Create',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.028,
                        fontWeight: FontWeight.w700,
                        color: SEColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: sw * 0.014),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.joinRoom),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: sw * 0.026,
                  vertical: sh * 0.008,
                ),
                decoration: BoxDecoration(
                  color: SEColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(sw * 0.022),
                  border: Border.all(
                    color: SEColors.primary.withValues(alpha: 0.35),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.login_rounded,
                      size: sw * 0.030,
                      color: SEColors.primaryLight,
                    ),
                    SizedBox(width: sw * 0.008),
                    Text(
                      'Join',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.028,
                        fontWeight: FontWeight.w700,
                        color: SEColors.primaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoomList extends StatelessWidget {
  final double sw, sh;
  final bool isTablet;
  final List<RoomModel> rooms;
  final bool isLoading;

  const _RoomList({
    required this.sw,
    required this.sh,
    required this.isTablet,
    required this.rooms,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Column(
        children: List.generate(
          3,
          (_) => Padding(
            padding: EdgeInsets.only(bottom: sh * 0.014),
            child: SEShimmerCard(
            sw: sw,
            sh: sh,
            height: sh * 0.115,
            borderRadius: sw * 0.040,
          ),
          ),
        ),
      );
    }

    if (rooms.isEmpty) {
      return SEEmptyState(
        icon: Icons.group_add_rounded,
        title: 'No Rooms Yet',
        subtitle: 'Create your first group to start splitting expenses',
        ctaLabel: 'Create Room',
        onCta: () => Get.toNamed(AppRoutes.createRoom),
        sw: sw,
        sh: sh,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rooms.length,
      separatorBuilder: (_, __) => SizedBox(height: sh * 0.014),
      itemBuilder: (_, i) {
        final room = rooms[i];
        final memberNames = room.members.map((m) => m.name).toList();
        return SERoomCard(
          name: room.name,
          category: room.category,
          updatedAt: _relativeTime(room.createdAt),
          memberNames: memberNames,
          memberCount: room.members.length,
          totalExpenses: '${room.expenseCount} txns',
          transactionCount: room.expenseCount,
          onTap: () => Get.toNamed(
            AppRoutes.roomDetail.replaceAll(':id', room.id),
            arguments: {'name': room.name, 'id': room.id},
          ),
          sw: sw,
          sh: sh,
          isTablet: isTablet,
        );
      },
    );
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _FAB extends StatelessWidget {
  final double sw;
  const _FAB({required this.sw});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.createRoom),
      child: Container(
        width: sw * 0.140,
        height: sw * 0.140,
        decoration: BoxDecoration(
          color: SEColors.accent,
          borderRadius: BorderRadius.circular(sw * 0.040),
          boxShadow: [
            BoxShadow(
              color: SEColors.accent.withValues(alpha: 0.30),
              blurRadius: sw * 0.06,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.add_rounded,
          color: SEColors.textDark,
          size: sw * 0.065,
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
