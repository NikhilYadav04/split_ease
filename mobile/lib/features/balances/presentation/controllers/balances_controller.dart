import 'package:get/get.dart';
import '../../data/models/balance_member_model.dart';
import '../../data/models/settlement_model.dart';
import '../../data/repositories/balances_repository_impl.dart';
import '../../../../core/cache/cache_service.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/socket_service.dart';
import '../../../../core/utils/debt_simplifier.dart';
import '../../../../core/utils/snackbar_utils.dart';

class BalancesController extends GetxController {
  final _repo = BalancesRepositoryImpl();

  final balances             = <BalanceMemberModel>[].obs;
  final settlements          = <SettlementModel>[].obs;
  final simplifiedSettlements = <SettlementModel>[].obs;
  final settledKeys          = <String>[].obs;
  final isLoading            = false.obs;
  final myNet                = Rxn<double>();
  final isSimplified         = true.obs;

  late final String roomId;
  late final String roomName;

  String? _myUserId;

  /// Returns the settlement list currently selected by the toggle.
  List<SettlementModel> get displayedSettlements =>
      isSimplified.value ? simplifiedSettlements : settlements;

  /// True when simplification actually reduces the transaction count.
  bool get simplificationHelps =>
      simplifiedSettlements.length < settlements.length;

  int get savedCount => settlements.length - simplifiedSettlements.length;

  void toggleSimplified() => isSimplified.value = !isSimplified.value;

  @override
  void onInit() {
    super.onInit();
    roomId   = Get.parameters['id'] ?? '';
    roomName = Get.arguments as String? ?? '';
    if (roomId.isNotEmpty) _init();
  }

  Future<void> _init() async {
    final user = await AuthService.instance.getUser();
    _myUserId = user?['id'] as String?;
    await fetchAll();
    SocketService.instance.on('balance:updated', (_) {
      CacheService.instance.invalidate('balances_$roomId');
      CacheService.instance.invalidate('user_stats');
      fetchAll();
    });
  }

  @override
  void onClose() {
    SocketService.instance.off('balance:updated');
    super.onClose();
  }

  Future<void> fetchAll({bool force = false}) async {
    if (!force) {
      final cached =
          CacheService.instance.get<Map<String, dynamic>>('balances_$roomId');
      if (cached != null) {
        balances.value    = cached['balances']    as List<BalanceMemberModel>;
        settlements.value = cached['settlements'] as List<SettlementModel>;
        settledKeys.clear();
        _updateMyNet();
        _computeSimplified();
        return;
      }
    }
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repo.getBalances(roomId),
        _repo.getSettlements(roomId),
      ]);
      balances.value    = results[0] as List<BalanceMemberModel>;
      settlements.value = results[1] as List<SettlementModel>;
      CacheService.instance.set(
        'balances_$roomId',
        {'balances': balances.toList(), 'settlements': settlements.toList()},
        ttl: const Duration(minutes: 2),
      );
      settledKeys.clear();
      _updateMyNet();
      _computeSimplified();
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void _updateMyNet() {
    if (_myUserId == null) return;
    final me = balances.firstWhereOrNull((b) => b.userId == _myUserId);
    myNet.value = me?.net;
  }

  void _computeSimplified() {
    simplifiedSettlements.value = simplifyDebts(balances.toList());
  }

  bool isSettled(SettlementModel s) => settledKeys.contains(s.key);

  Future<void> markSettled(SettlementModel s) async {
    settledKeys.add(s.key);
    try {
      await _repo.markSettled(roomId, s.fromUserId, s.toUserId, s.amount);
      CacheService.instance.invalidate('balances_$roomId');
      CacheService.instance.invalidate('user_stats');
      await fetchAll();
    } on ApiException catch (e) {
      settledKeys.remove(s.key);
      showErrorSnackbar(e.message);
    }
  }
}
