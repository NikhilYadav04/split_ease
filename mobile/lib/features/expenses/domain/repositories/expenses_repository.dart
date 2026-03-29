import '../../data/models/expense_model.dart';

abstract class ExpensesRepository {
  Future<List<ExpenseModel>> getExpenses(String roomId);

  Future<ExpenseModel> addExpense({
    required String roomId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
    String? description,
  });

  Future<ExpenseModel> updateExpense({
    required String roomId,
    required String expenseId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
  });

  Future<void> deleteExpense(String roomId, String expenseId);
}
