import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_remote_datasource.dart';
import '../models/expense_model.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final _ds = ExpensesRemoteDataSource();

  @override
  Future<List<ExpenseModel>> getExpenses(String roomId) =>
      _ds.getExpenses(roomId);

  @override
  Future<ExpenseModel> addExpense({
    required String roomId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
    String? description,
  }) =>
      _ds.addExpense(
        roomId: roomId,
        name: name,
        category: category,
        amount: amount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
        description: description,
      );

  @override
  Future<ExpenseModel> updateExpense({
    required String roomId,
    required String expenseId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
  }) =>
      _ds.updateExpense(
        roomId: roomId,
        expenseId: expenseId,
        name: name,
        category: category,
        amount: amount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
      );

  @override
  Future<void> deleteExpense(String roomId, String expenseId) =>
      _ds.deleteExpense(roomId, expenseId);
}
