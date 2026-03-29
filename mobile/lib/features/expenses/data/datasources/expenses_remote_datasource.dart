import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/expense_model.dart';

class ExpensesRemoteDataSource {
  final _client = ApiClient.instance;

  Future<List<ExpenseModel>> getExpenses(String roomId) async {
    try {
      final data = await _client.get('/rooms/$roomId/expenses');
      final list = data['data'] as List<dynamic>;
      return list
          .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load expenses');
    }
  }

  Future<ExpenseModel> addExpense({
    required String roomId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
    String? description,
  }) async {
    try {
      final data = await _client.post(
        '/rooms/$roomId/expenses',
        data: {
          'name': name,
          'category': category,
          'amount': amount,
          'paidById': paidById,
          'splitType': splitType,
          'participants': participants,
          if (description != null && description.isNotEmpty)
            'description': description,
        },
      );
      return ExpenseModel.fromJson(data['data'] as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to add expense');
    }
  }

  Future<ExpenseModel> updateExpense({
    required String roomId,
    required String expenseId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
  }) async {
    try {
      final data = await _client.put(
        '/rooms/$roomId/expenses/$expenseId',
        data: {
          'name': name,
          'category': category,
          'amount': amount,
          'paidById': paidById,
          'splitType': splitType,
          'participants': participants,
        },
      );
      return ExpenseModel.fromJson(data['data'] as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update expense');
    }
  }

  Future<void> deleteExpense(String roomId, String expenseId) async {
    try {
      await _client.delete('/rooms/$roomId/expenses/$expenseId');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to delete expense');
    }
  }
}
