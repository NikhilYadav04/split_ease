import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/balance_member_model.dart';
import '../models/settlement_model.dart';

class BalancesRemoteDataSource {
  final _client = ApiClient.instance;

  Future<List<BalanceMemberModel>> getBalances(String roomId) async {
    try {
      final res = await _client.get('/rooms/$roomId/balances');
      return (res['data'] as List<dynamic>)
          .map((e) => BalanceMemberModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    }
  }

  Future<List<SettlementModel>> getSettlements(String roomId) async {
    try {
      final res = await _client.get('/rooms/$roomId/settlements');
      return (res['data'] as List<dynamic>)
          .map((e) => SettlementModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    }
  }

  Future<void> markSettled(
    String roomId,
    String fromUserId,
    String toUserId,
    double amount,
  ) async {
    await _client.post('/rooms/$roomId/settlements', data: {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
    });
  }
}
