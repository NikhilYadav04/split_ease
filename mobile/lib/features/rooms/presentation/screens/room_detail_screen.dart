import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/bottom_nav.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/expense_card.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/shimmer_card.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../balances/data/models/settlement_model.dart';
import '../../../rooms/data/models/room_member_model.dart';
import '../controllers/rooms_controller.dart';

class RoomDetailScreen extends StatefulWidget {
  const RoomDetailScreen({super.key});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  int _visibleCount = 3;
  String _currentUserId = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _loadCurrentUser();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roomId = Get.parameters['id'] ?? '';
      if (roomId.isNotEmpty) {
        final ctrl = Get.find<RoomsController>();
        ctrl.fetchRoomDetail(roomId);
        ctrl.connectToRoom(roomId);
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    final roomId = Get.parameters['id'] ?? '';
    if (roomId.isNotEmpty) {
      final ctrl = Get.find<RoomsController>();
      ctrl.searchQuery.value = '';
      ctrl.disconnectFromRoom(roomId);
    }
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    final user = await AuthService.instance.getUser();
    if (mounted) {
      setState(() => _currentUserId = user?['id'] as String? ?? '');
    }
  }

  bool get _currentUserIsAdmin {
    final ctrl = Get.find<RoomsController>();
    final members = ctrl.currentRoom.value?.members ?? [];
    return members.any((m) => m.userId == _currentUserId && m.isAdmin);
  }

  void _showRemoveSheet(RoomMemberModel member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SEColors.surfaceDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                color: SEColors.greyLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SEColors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      member.initial,
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: SEColors.primaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    member.name,
                    style: const TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: SEColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Divider(color: SEColors.divider.withValues(alpha: 0.5), height: 1),
            ListTile(
              leading: const Icon(
                Icons.person_remove_rounded,
                color: SEColors.negative,
              ),
              title: const Text(
                'Remove from Room',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: SEColors.negative,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmRemove(member);  // member is RoomMemberModel
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmRemove(RoomMemberModel member) {
    final roomId = Get.parameters['id'] ?? '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SEColors.surfaceDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove Member',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
            color: SEColors.textPrimary,
          ),
        ),
        content: Text(
          'Remove ${member.name} from this room? This action cannot be undone.',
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
              Get.find<RoomsController>().removeMember(roomId, member.userId);
            },
            child: const Text(
              'Remove',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w700,
                color: SEColors.negative,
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
    final ctrl = Get.find<RoomsController>();
    final roomId = Get.parameters['id'] ?? '';
    final args = Get.arguments as Map? ?? {};
    final fallbackName = args['name'] as String? ?? 'Loading...';

    return Scaffold(
      backgroundColor: SEColors.background,
      floatingActionButton: _FAB(sw: sw, roomId: roomId),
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
          SafeArea(
            child: Column(
              children: [
                _AppBar(sw: sw, sh: sh),
                Expanded(
                  child: RefreshIndicator(
                    color: SEColors.primary,
                    backgroundColor: SEColors.surface,
                    onRefresh: () {
                      final roomId = Get.parameters['id'] ?? '';
                      return ctrl.fetchRoomDetail(roomId, force: true);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? sw * 0.05 : sw * 0.048,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero + Members react to currentRoom updates
                        Obx(() {
                          final room = ctrl.currentRoom.value;
                          final roomName = room?.name ?? fallbackName;
                          final members = room?.members ?? [];
                          final online = ctrl.onlineCount.value;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _HeroBanner(
                                sw: sw,
                                sh: sh,
                                roomName: roomName,
                                roomId: roomId,
                                roomCode: room?.code ?? '',
                                memberCount: members.length,
                                onlineCount: online,
                              ),

                              SizedBox(height: sh * 0.028),

                              _SectionRow(
                                left: 'Members',
                                right: '${members.length} people',
                                sw: sw,
                                sh: sh,
                              ),
                              SizedBox(height: sh * 0.014),
                              SizedBox(
                                height: sh * 0.145,
                                child: ctrl.isLoadingDetail.value
                                    ? ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: 3,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: sw * 0.022),
                                        itemBuilder: (_, __) => SizedBox(
                                          width: sw * 0.18,
                                          child: SEShimmerCard(
                                            sw: sw,
                                            sh: sh,
                                            height: sw * 0.130,
                                            borderRadius: sw * 0.065,
                                          ),
                                        ),
                                      )
                                    : ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: members.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: sw * 0.022),
                                        itemBuilder: (_, i) {
                                          final member = members[i];
                                          final isMe =
                                              member.userId == _currentUserId;
                                          final canRemove =
                                              _currentUserIsAdmin && !isMe;
                                          return _AvatarItem(
                                            member: member,
                                            sw: sw,
                                            sh: sh,
                                            isMe: isMe,
                                            canRemove: canRemove,
                                            onRemoveTap: canRemove
                                                ? () =>
                                                    _showRemoveSheet(member)
                                                : null,
                                          );
                                        },
                                      ),
                              ),
                            ],
                          );
                        }),

                        SizedBox(height: sh * 0.026),

                        // Expenses section
                        Obx(() {
                          final expList = ctrl.filteredExpenses;
                          final allExpenses = ctrl.expenses;
                          final total = allExpenses.fold<double>(
                            0, (s, e) => s + e.amount,
                          );
                          final visibleCount = min(_visibleCount, expList.length);
                          final hasMore = _visibleCount < expList.length;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionRow(
                                left: 'Expenses',
                                right: ctrl.isLoadingExpenses.value
                                    ? '— items'
                                    : '₹${total.toStringAsFixed(0)} · ${allExpenses.length} items',
                                sw: sw,
                                sh: sh,
                              ),
                              SizedBox(height: sh * 0.014),
                              // Search bar
                              Container(
                                height: sh * 0.054,
                                decoration: BoxDecoration(
                                  color: SEColors.surfaceDeep,
                                  borderRadius: BorderRadius.circular(sw * 0.030),
                                  border: Border.all(color: SEColors.inputBorder, width: 1),
                                ),
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (v) => ctrl.searchQuery.value = v,
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.034,
                                    color: SEColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search expenses...',
                                    hintStyle: TextStyle(
                                      fontFamily: 'DM Sans',
                                      fontSize: sw * 0.034,
                                      color: SEColors.textMuted,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      color: SEColors.textMuted,
                                      size: sw * 0.042,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(vertical: sh * 0.014),
                                  ),
                                ),
                              ),
                              SizedBox(height: sh * 0.014),

                              if (ctrl.isLoadingExpenses.value)
                                Column(
                                  children: List.generate(
                                    3,
                                    (_) => Padding(
                                      padding: EdgeInsets.only(
                                        bottom: sh * 0.012,
                                      ),
                                      child: SEShimmerCard(
                                        sw: sw,
                                        sh: sh,
                                        height: sh * 0.088,
                                        borderRadius: sw * 0.040,
                                      ),
                                    ),
                                  ),
                                )
                              else if (expList.isEmpty)
                                SEEmptyState(
                                  icon: Icons.receipt_long_rounded,
                                  title: 'No Expenses Yet',
                                  subtitle:
                                      'Add the first expense for this trip',
                                  ctaLabel: 'Add Expense',
                                  onCta: () => Get.toNamed(
                                    AppRoutes.addExpense
                                        .replaceAll(':id', roomId),
                                  ),
                                  sw: sw,
                                  sh: sh,
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: visibleCount,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: sh * 0.012),
                                  itemBuilder: (_, i) {
                                    final e = expList[i];
                                    return SEExpenseCard(
                                      name: e.name,
                                      paidBy: e.paidByName,
                                      amount: e.formattedAmount,
                                      category: e.category,
                                      sw: sw,
                                      sh: sh,
                                      isTablet: isTablet,
                                      onTap: () => Get.toNamed(
                                        AppRoutes.expenseDetail
                                            .replaceAll(':id', roomId)
                                            .replaceAll(':eid', e.id),
                                        arguments: e,
                                      ),
                                    );
                                  },
                                ),

                              if (hasMore) ...[
                                SizedBox(height: sh * 0.016),
                                Center(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _visibleCount += 3),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: sw * 0.048,
                                        vertical: sh * 0.012,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          sw * 0.06,
                                        ),
                                        border: Border.all(
                                          color: SEColors.primary
                                              .withValues(alpha: 0.30),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.expand_more_rounded,
                                            size: sw * 0.036,
                                            color: SEColors.primaryLight,
                                          ),
                                          SizedBox(width: sw * 0.010),
                                          Text(
                                            'Load More',
                                            style: TextStyle(
                                              fontFamily: 'DM Sans',
                                              fontSize: sw * 0.030,
                                              fontWeight: FontWeight.w600,
                                              color: SEColors.primaryLight,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        }),

                        SizedBox(height: sh * 0.026),

                        // Settlements section
                        Obx(() {
                          final list = ctrl.roomSettlements;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionRow(
                                left: 'Settlements',
                                right: list.isEmpty ? 'All clear' : '${list.length} pending',
                                sw: sw,
                                sh: sh,
                              ),
                              SizedBox(height: sh * 0.014),
                              if (list.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sw * 0.042,
                                    vertical: sh * 0.018,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SEColors.surfaceDeep,
                                    borderRadius: BorderRadius.circular(sw * 0.036),
                                    border: Border.all(color: SEColors.inputBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: sw * 0.090,
                                        height: sw * 0.090,
                                        decoration: BoxDecoration(
                                          color: SEColors.positive.withValues(alpha: 0.10),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: SEColors.positive,
                                          size: sw * 0.042,
                                        ),
                                      ),
                                      SizedBox(width: sw * 0.034),
                                      Text(
                                        'All settled up!',
                                        style: TextStyle(
                                          fontFamily: 'DM Sans',
                                          fontSize: sw * 0.036,
                                          fontWeight: FontWeight.w600,
                                          color: SEColors.positive,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Column(
                                  children: [
                                    ...list.map((s) => _SettlementRow(
                                      settlement: s,
                                      sw: sw,
                                      sh: sh,
                                      onSettle: () => Get.toNamed(
                                        AppRoutes.balance.replaceAll(':id', roomId),
                                        arguments: ctrl.currentRoom.value?.name ?? '',
                                      ),
                                    )),
                                  ],
                                ),
                            ],
                          );
                        }),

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

class _AppBar extends StatelessWidget {
  final double sw, sh;
  const _AppBar({required this.sw, required this.sh});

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

class _HeroBanner extends StatelessWidget {
  final double sw, sh;
  final String roomName, roomId, roomCode;
  final int memberCount;
  final int onlineCount;
  const _HeroBanner({
    required this.sw,
    required this.sh,
    required this.roomName,
    required this.roomId,
    required this.roomCode,
    required this.memberCount,
    required this.onlineCount,
  });

  void _showInviteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SEColors.surfaceDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.06,
            vertical: sh * 0.016,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: SEColors.greyLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Invite to Room',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.048,
                  fontWeight: FontWeight.w700,
                  color: SEColors.textPrimary,
                ),
              ),
              SizedBox(height: sh * 0.006),
              Text(
                'Scan QR or share the room code',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.032,
                  color: SEColors.textSecondary,
                ),
              ),
              SizedBox(height: sh * 0.018),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: QrImageView(
                  data: roomCode,
                  size: sw * 0.52,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF6C63FF),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              SizedBox(height: sh * 0.016),
              Text(
                roomCode,
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.072,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                  color: SEColors.textPrimary,
                ),
              ),
              SizedBox(height: sh * 0.018),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: roomCode));
                  Navigator.pop(ctx);
                  Get.snackbar(
                    '',
                    '',
                    titleText: const Text(
                      'Code copied!',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: SEColors.textPrimary,
                      ),
                    ),
                    messageText: const Text(
                      'Share it with your friends',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 13,
                        color: SEColors.textSecondary,
                      ),
                    ),
                    backgroundColor: SEColors.surfaceDeep,
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                    margin: const EdgeInsets.all(16),
                    borderRadius: 14,
                    icon: const Icon(Icons.copy_rounded, color: SEColors.accent),
                    borderColor: SEColors.inputBorder,
                    borderWidth: 1,
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: sh * 0.056,
                  decoration: BoxDecoration(
                    color: SEColors.accent,
                    borderRadius: BorderRadius.circular(sw * 0.030),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.copy_rounded, color: SEColors.textDark, size: 18),
                      SizedBox(width: sw * 0.018),
                      Text(
                        'Copy Code',
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: sw * 0.038,
                          fontWeight: FontWeight.w700,
                          color: SEColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: sh * 0.012),
            ],
          ),
        ),
      ),
    );
  }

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
            'CURRENT ROOM',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.022,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.4,
              color: SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.006),
          Text(
            roomName,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: sw * 0.068,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              color: SEColors.textPrimary,
              height: 1.05,
            ),
          ),
          SizedBox(height: sh * 0.004),
          Row(
            children: [
              Text(
                '$memberCount member${memberCount == 1 ? '' : 's'}',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.032,
                  color: SEColors.textSecondary,
                ),
              ),
              if (onlineCount > 0) ...[
                SizedBox(width: sw * 0.018),
                Container(
                  width: sw * 0.018,
                  height: sw * 0.018,
                  decoration: const BoxDecoration(
                    color: SEColors.online,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: sw * 0.010),
                Text(
                  '$onlineCount online',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.032,
                    color: SEColors.online,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: sh * 0.022),

          Row(
            children: [
              _HeroAction(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Balance',
                onTap: () =>
                    Get.toNamed(
                      AppRoutes.balance.replaceAll(':id', roomId),
                      arguments: roomName,
                    ),
                sw: sw,
                sh: sh,
              ),
              SizedBox(width: sw * 0.022),
              _HeroAction(
                icon: Icons.bar_chart_rounded,
                label: 'Analytics',
                onTap: () => Get.toNamed(
                  AppRoutes.analytics.replaceAll(':id', roomId),
                  arguments: {
                    'roomName': roomName,
                    'memberCount': memberCount,
                  },
                ),
                sw: sw,
                sh: sh,
              ),
              SizedBox(width: sw * 0.022),
              _HeroAction(
                icon: Icons.download_rounded,
                label: 'Export',
                onTap: () =>
                    Get.toNamed(AppRoutes.export_.replaceAll(':id', roomId)),
                sw: sw,
                sh: sh,
              ),
              SizedBox(width: sw * 0.022),
              _HeroAction(
                icon: Icons.qr_code_rounded,
                label: 'Invite',
                onTap: () => _showInviteSheet(context),
                sw: sw,
                sh: sh,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double sw, sh;

  const _HeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.018,
            vertical: sh * 0.014,
          ),
          decoration: BoxDecoration(
            color: SEColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(sw * 0.028),
            border: Border.all(
              color: SEColors.primary.withValues(alpha: 0.22),
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: sw * 0.048, color: SEColors.primaryLight),
              SizedBox(height: sh * 0.006),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.026,
                  fontWeight: FontWeight.w600,
                  color: SEColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

class _AvatarItem extends StatelessWidget {
  final RoomMemberModel member;
  final double sw, sh;
  final bool isMe;
  final bool canRemove;
  final VoidCallback? onRemoveTap;

  const _AvatarItem({
    required this.member,
    required this.sw,
    required this.sh,
    required this.isMe,
    required this.canRemove,
    this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = sw * 0.130;

    return SizedBox(
      width: sw * 0.200,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: isMe
                      ? SEColors.primary.withValues(alpha: 0.18)
                      : SEColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isMe
                        ? SEColors.primary.withValues(alpha: 0.45)
                        : SEColors.inputBorder,
                    width: isMe ? 1.5 : 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  member.initial,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.048,
                    fontWeight: FontWeight.w700,
                    color: isMe ? SEColors.primary : SEColors.primaryLight,
                  ),
                ),
              ),
              // Crown badge — top left for admin
              if (member.isAdmin)
                Positioned(
                  top: -4,
                  left: -4,
                  child: Container(
                    width: sw * 0.054,
                    height: sw * 0.054,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1500),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.55),
                        width: 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: sw * 0.028,
                      color: const Color(0xFFFFD700),
                    ),
                  ),
                ),
              // Remove button — top right for non-you members when admin
              if (canRemove)
                Positioned(
                  top: -4,
                  right: -4,
                  child: GestureDetector(
                    onTap: onRemoveTap,
                    child: Container(
                      width: sw * 0.054,
                      height: sw * 0.054,
                      decoration: BoxDecoration(
                        color: SEColors.surfaceDeep,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SEColors.greyLight,
                          width: 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.more_vert_rounded,
                        size: sw * 0.028,
                        color: SEColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: sh * 0.007),
          Text(
            isMe ? 'You' : member.name,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.028,
              fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
              color: isMe ? SEColors.primaryLight : SEColors.textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (member.isAdmin) ...[
            SizedBox(height: sh * 0.003),
            Text(
              'ADMIN',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.020,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: const Color(0xFFFFD700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FAB extends StatelessWidget {
  final double sw;
  final String roomId;
  const _FAB({required this.sw, required this.roomId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.addExpense.replaceAll(':id', roomId)),
      child: Container(
        width: sw * 0.140,
        height: sw * 0.140,
        decoration: BoxDecoration(
          color: SEColors.accent,
          borderRadius: BorderRadius.circular(sw * 0.040),
          boxShadow: [
            BoxShadow(
              color: SEColors.accent.withValues(alpha: 0.28),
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

class _SettlementRow extends StatelessWidget {
  final SettlementModel settlement;
  final double sw, sh;
  final VoidCallback onSettle;

  const _SettlementRow({
    required this.settlement,
    required this.sw,
    required this.sh,
    required this.onSettle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: sh * 0.010),
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.042,
        vertical: sh * 0.014,
      ),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.036),
        border: Border.all(color: SEColors.inputBorder),
      ),
      child: Row(
        children: [
          // From avatar
          Container(
            width: sw * 0.082,
            height: sw * 0.082,
            decoration: BoxDecoration(
              color: SEColors.negative.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              settlement.fromName.isNotEmpty ? settlement.fromName[0].toUpperCase() : '?',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.034,
                fontWeight: FontWeight.w700,
                color: SEColors.negative,
              ),
            ),
          ),
          SizedBox(width: sw * 0.020),
          Icon(Icons.arrow_forward_rounded, size: sw * 0.034, color: SEColors.textMuted),
          SizedBox(width: sw * 0.020),
          // To avatar
          Container(
            width: sw * 0.082,
            height: sw * 0.082,
            decoration: BoxDecoration(
              color: SEColors.positive.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              settlement.toName.isNotEmpty ? settlement.toName[0].toUpperCase() : '?',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.034,
                fontWeight: FontWeight.w700,
                color: SEColors.positive,
              ),
            ),
          ),
          SizedBox(width: sw * 0.026),
          Expanded(
            child: Text(
              '${settlement.fromName} → ${settlement.toName}',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: sw * 0.032,
                fontWeight: FontWeight.w500,
                color: SEColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: sw * 0.016),
          Text(
            settlement.formattedAmount,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: sw * 0.038,
              fontWeight: FontWeight.w700,
              color: SEColors.negative,
            ),
          ),
          SizedBox(width: sw * 0.016),
          GestureDetector(
            onTap: onSettle,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.028,
                vertical: sh * 0.006,
              ),
              decoration: BoxDecoration(
                color: SEColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(sw * 0.020),
                border: Border.all(
                  color: SEColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                'Settle',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: sw * 0.026,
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
