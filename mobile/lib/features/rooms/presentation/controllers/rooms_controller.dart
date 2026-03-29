import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/cache/cache_service.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/network/socket_service.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../expenses/data/models/expense_model.dart';
import '../../../expenses/data/repositories/expenses_repository_impl.dart';
import '../../data/models/activity_item_model.dart';
import '../../data/models/room_model.dart';
import '../../data/repositories/rooms_repository_impl.dart';
import '../../../balances/data/models/settlement_model.dart';
import '../../../balances/data/repositories/balances_repository_impl.dart';

class RoomsController extends GetxController {
  final _repo        = RoomsRepositoryImpl();
  final _expRepo     = ExpensesRepositoryImpl();
  final _balRepo     = BalancesRepositoryImpl();

  // ── Nav ──────────────────────────────────────────────────────────────────────
  final navIndex = 0.obs;

  void onNavTap(int i) => navIndex.value = i;

  // ── Home: room list ──────────────────────────────────────────────────────────
  final rooms          = <RoomModel>[].obs;
  final isLoadingRooms = false.obs;
  final pendingCount   = 0.obs;
  final settledCount   = 0.obs;

  Future<void> fetchRooms({bool force = false}) async {
    if (!force) {
      // Layer 1: in-memory
      final cached = CacheService.instance.get<List<RoomModel>>('rooms');
      if (cached != null) {
        rooms.value = cached;
        fetchUserStats();
        return;
      }
      // Layer 2: disk (survives app restart)
      final diskRooms = CacheService.instance.getFromDisk<List<RoomModel>>(
        'rooms',
        (data) => (data as List)
            .map((e) => RoomModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
      if (diskRooms != null) {
        rooms.value = diskRooms;
        CacheService.instance.set('rooms', diskRooms,
            ttl: const Duration(minutes: 3));
        fetchUserStats();
        return;
      }
    }
    isLoadingRooms.value = true;
    try {
      rooms.value = await _repo.getRooms();
      CacheService.instance.set('rooms', rooms.toList(),
          ttl: const Duration(minutes: 3));
      CacheService.instance.setToDisk(
        'rooms',
        rooms.map((r) => r.toJson()).toList(),
      );
      fetchUserStats(force: force);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoadingRooms.value = false;
    }
  }

  Future<void> fetchUserStats({bool force = false}) async {
    try {
      if (!force) {
        // Layer 1: in-memory
        final cached =
            CacheService.instance.get<Map<String, dynamic>>('user_stats');
        if (cached != null) {
          pendingCount.value = cached['pendingCount'] as int? ?? 0;
          settledCount.value = cached['settledCount'] as int? ?? 0;
          return;
        }
        // Layer 2: disk
        final diskStats =
            CacheService.instance.getFromDisk<Map<String, dynamic>>(
          'user_stats',
          (data) => Map<String, dynamic>.from(data as Map),
        );
        if (diskStats != null) {
          pendingCount.value = diskStats['pendingCount'] as int? ?? 0;
          settledCount.value = diskStats['settledCount'] as int? ?? 0;
          CacheService.instance.set('user_stats', diskStats,
              ttl: const Duration(minutes: 3));
          return;
        }
      }
      final res = await ApiClient.instance.get('/user/stats') as Map<String, dynamic>;
      final data = res['data'] as Map<String, dynamic>? ?? {};
      CacheService.instance.set('user_stats', data,
          ttl: const Duration(minutes: 3));
      CacheService.instance.setToDisk('user_stats', data);
      pendingCount.value = data['pendingCount'] as int? ?? 0;
      settledCount.value = data['settledCount'] as int? ?? 0;
    } catch (_) {}
  }

  // ── Room detail ──────────────────────────────────────────────────────────────
  final currentRoom         = Rxn<RoomModel>();
  final isLoadingDetail     = false.obs;
  final isLoadingExpenses   = false.obs;
  final roomSettlements     = <SettlementModel>[].obs;

  /// Fetches room detail, expenses, and settlements in parallel.
  Future<void> fetchRoomDetail(String roomId, {bool force = false}) async {
    if (!force) {
      final cached =
          CacheService.instance.get<Map<String, dynamic>>('room_detail_$roomId');
      if (cached != null) {
        currentRoom.value     = cached['room']        as RoomModel;
        expenses.value        = cached['expenses']    as List<ExpenseModel>;
        roomSettlements.value = cached['settlements'] as List<SettlementModel>;
        return;
      }
    }
    isLoadingDetail.value   = true;
    isLoadingExpenses.value = true;
    try {
      final results = await Future.wait<dynamic>([
        _repo.getRoomDetail(roomId),
        _expRepo.getExpenses(roomId),
        _balRepo.getSettlements(roomId),
      ]);
      currentRoom.value     = results[0] as RoomModel;
      expenses.value        = results[1] as List<ExpenseModel>;
      roomSettlements.value = results[2] as List<SettlementModel>;
      CacheService.instance.set(
        'room_detail_$roomId',
        {
          'room':        currentRoom.value,
          'expenses':    expenses.toList(),
          'settlements': roomSettlements.toList(),
        },
        ttl: const Duration(minutes: 5),
      );
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoadingDetail.value   = false;
      isLoadingExpenses.value = false;
    }
  }

  Future<void> removeMember(String roomId, String userId) async {
    try {
      await _repo.removeMember(roomId, userId);
      CacheService.instance.invalidate('room_detail_$roomId');
      CacheService.instance.invalidate('rooms');
      await fetchRoomDetail(roomId);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    }
  }

  // ── Create room ──────────────────────────────────────────────────────────────
  final isCreatingRoom = false.obs;

  Future<void> createRoom(
    String name,
    String? description,
    bool isTrip,
  ) async {
    isCreatingRoom.value = true;
    try {
      final room = await _repo.createRoom(name, description, isTrip);
      rooms.insert(0, room);
      CacheService.instance.invalidate('rooms');
      Get.back();
      Get.toNamed(
        AppRoutes.roomDetail.replaceAll(':id', room.id),
        arguments: {'name': room.name, 'id': room.id},
      );
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isCreatingRoom.value = false;
    }
  }

  // ── Join room ────────────────────────────────────────────────────────────────
  final isJoiningRoom = false.obs;

  Future<void> joinRoom(String code) async {
    isJoiningRoom.value = true;
    try {
      final room = await _repo.joinRoom(code);
      rooms.insert(0, room);
      CacheService.instance.invalidate('rooms');
      navIndex.value = 0;
      Get.offAllNamed(AppRoutes.main);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isJoiningRoom.value = false;
    }
  }

  // ── Expenses ─────────────────────────────────────────────────────────────────
  final expenses          = <ExpenseModel>[].obs;
  final isDeletingExpense = false.obs;
  final searchQuery       = ''.obs;

  List<ExpenseModel> get filteredExpenses {
    if (searchQuery.value.isEmpty) return expenses;
    final q = searchQuery.value.toLowerCase();
    return expenses
        .where((e) =>
            e.name.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q))
        .toList();
  }

  Future<void> fetchExpenses(String roomId) async {
    isLoadingExpenses.value = true;
    try {
      expenses.value = await _expRepo.getExpenses(roomId);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoadingExpenses.value = false;
    }
  }

  Future<void> deleteExpense(String roomId, String expenseId) async {
    isDeletingExpense.value = true;
    try {
      await _expRepo.deleteExpense(roomId, expenseId);
      expenses.removeWhere((e) => e.id == expenseId);
      CacheService.instance.invalidate('room_detail_$roomId');
      CacheService.instance.invalidate('analytics_$roomId');
      CacheService.instance.invalidate('activity');
      CacheService.instance.invalidate('user_stats');
      Get.back();
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isDeletingExpense.value = false;
    }
  }

  // ── Activity feed ─────────────────────────────────────────────────────────────
  final activityItems     = <ActivityItemModel>[].obs;
  final isLoadingActivity = false.obs;

  Future<void> fetchActivity({bool force = false}) async {
    if (!force) {
      final cached =
          CacheService.instance.get<List<ActivityItemModel>>('activity');
      if (cached != null) {
        activityItems.value = cached;
        return;
      }
    }
    isLoadingActivity.value = true;
    try {
      if (rooms.isEmpty) await fetchRooms();
      final user = await AuthService.instance.getUser();
      final myUserId = user?['id'] as String?;

      final allLists = await Future.wait(
        rooms.map((r) => _expRepo
            .getExpenses(r.id)
            .then((exps) => exps
                .map((e) => ActivityItemModel(
                      expense: e,
                      roomName: r.name,
                      myUserId: myUserId,
                    ))
                .toList())),
      );

      final items = allLists
          .expand((list) => list)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      activityItems.value = items;
      CacheService.instance.set('activity', items,
          ttl: const Duration(minutes: 2));
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoadingActivity.value = false;
    }
  }

  // ── Real-time (Socket.IO) ─────────────────────────────────────────────────────
  final onlineCount = 0.obs;

  Future<void> connectToRoom(String roomId) async {
    await SocketService.instance.connect();
    SocketService.instance.joinRoom(roomId);

    SocketService.instance.on('expense:added', (data) {
      try {
        final expMap = (data as Map)['expense'] as Map<String, dynamic>;
        expenses.insert(0, ExpenseModel.fromJson(expMap));
        CacheService.instance.invalidate('room_detail_$roomId');
        CacheService.instance.invalidate('analytics_$roomId');
        CacheService.instance.invalidate('activity');
        CacheService.instance.invalidate('user_stats');
      } catch (_) {}
    });

    SocketService.instance.on('expense:updated', (data) {
      try {
        final expMap = (data as Map)['expense'] as Map<String, dynamic>;
        final exp = ExpenseModel.fromJson(expMap);
        final idx = expenses.indexWhere((e) => e.id == exp.id);
        if (idx != -1) expenses[idx] = exp;
        CacheService.instance.invalidate('room_detail_$roomId');
        CacheService.instance.invalidate('analytics_$roomId');
        CacheService.instance.invalidate('activity');
      } catch (_) {}
    });

    SocketService.instance.on('expense:deleted', (data) {
      final id = data is Map ? data['expenseId'] as String? : null;
      if (id != null) expenses.removeWhere((e) => e.id == id);
      CacheService.instance.invalidate('room_detail_$roomId');
      CacheService.instance.invalidate('analytics_$roomId');
      CacheService.instance.invalidate('activity');
      CacheService.instance.invalidate('user_stats');
    });

    SocketService.instance.on('room:online_members', (data) {
      onlineCount.value = data is Map ? (data['count'] as int? ?? 0) : 0;
    });

    SocketService.instance.on('balance:updated', (data) {
      try {
        final list = (data as Map)['settlements'] as List<dynamic>;
        roomSettlements.value = list
            .map((e) => SettlementModel.fromJson(e as Map<String, dynamic>))
            .toList();
        CacheService.instance.invalidate('balances_$roomId');
        CacheService.instance.invalidate('user_stats');
      } catch (_) {}
    });

    SocketService.instance.on('room:member_joined', (data) async {
      final user = data is Map ? data['user'] as Map? : null;
      final name = (user?['name'] as String?) ?? 'Someone';
      CacheService.instance.invalidate('room_detail_$roomId');
      CacheService.instance.invalidate('rooms');
      fetchRoomDetail(roomId);
      Get.snackbar(
        '',
        '',
        titleText: Text(
          '$name joined the room',
          style: const TextStyle(
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: SEColors.textPrimary,
          ),
        ),
        messageText: const Text(
          'A new member is here',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 13,
            color: SEColors.textSecondary,
          ),
        ),
        backgroundColor: SEColors.surfaceDeep,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        icon: const Icon(Icons.person_add_rounded, color: SEColors.accent),
        borderColor: SEColors.inputBorder,
        borderWidth: 1,
      );
    });

    // online count is updated via room:online_members broadcast — no extra fetch needed
    SocketService.instance.on('room:member_left', (_) {});

    SocketService.instance.on('room:member_removed', (_) {
      CacheService.instance.invalidate('room_detail_$roomId');
      CacheService.instance.invalidate('rooms');
      fetchRoomDetail(roomId);
    });
  }

  void disconnectFromRoom(String roomId) {
    SocketService.instance.leaveRoom(roomId);
    for (final event in [
      'expense:added',
      'expense:updated',
      'expense:deleted',
      'room:online_members',
      'room:member_joined',
      'room:member_left',
      'room:member_removed',
      'balance:updated',
    ]) {
      SocketService.instance.off(event);
    }
    onlineCount.value = 0;
  }

  // ── PDF Export ────────────────────────────────────────────────────────────────
  final isExportingPdf = false.obs;

  Future<void> downloadPdf(String roomId) async {
    isExportingPdf.value = true;
    try {
      final token = await AuthService.instance.getAccessToken();
      final dio = Dio();
      final response = await dio.get<List<int>>(
        '${AppConstants.baseUrl}/rooms/$roomId/export/pdf',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/splitease-report-$roomId.pdf');
      await file.writeAsBytes(response.data ?? []);
      await OpenFile.open(file.path);
    } on DioException catch (e) {
      showErrorSnackbar(e.message ?? 'Export failed');
    } finally {
      isExportingPdf.value = false;
    }
  }
}
