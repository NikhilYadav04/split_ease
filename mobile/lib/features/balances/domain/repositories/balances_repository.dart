import '../../data/models/balance_member_model.dart';
import '../../data/models/settlement_model.dart';

abstract class BalancesRepository {
  Future<List<BalanceMemberModel>> getBalances(String roomId);
  Future<List<SettlementModel>> getSettlements(String roomId);
  Future<void> markSettled(
    String roomId,
    String fromUserId,
    String toUserId,
    double amount,
  );
}
