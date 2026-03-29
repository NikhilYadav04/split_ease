import '../../domain/repositories/balances_repository.dart';
import '../datasources/balances_remote_datasource.dart';
import '../models/balance_member_model.dart';
import '../models/settlement_model.dart';

class BalancesRepositoryImpl implements BalancesRepository {
  final _ds = BalancesRemoteDataSource();

  @override
  Future<List<BalanceMemberModel>> getBalances(String roomId) =>
      _ds.getBalances(roomId);

  @override
  Future<List<SettlementModel>> getSettlements(String roomId) =>
      _ds.getSettlements(roomId);

  @override
  Future<void> markSettled(
    String roomId,
    String fromUserId,
    String toUserId,
    double amount,
  ) => _ds.markSettled(roomId, fromUserId, toUserId, amount);
}
