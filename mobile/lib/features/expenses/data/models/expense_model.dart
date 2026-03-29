import 'expense_split_model.dart';

class ExpenseModel {
  final String id;
  final String roomId;
  final String name;
  final String category;
  final String paidById;
  final String paidByName;
  final String splitType;
  final double amount;
  final String? description;
  final DateTime timestamp;
  final DateTime createdAt;
  final List<ExpenseSplitModel> splits;

  const ExpenseModel({
    required this.id,
    required this.roomId,
    required this.name,
    required this.category,
    required this.paidById,
    required this.paidByName,
    required this.splitType,
    required this.amount,
    this.description,
    required this.timestamp,
    required this.createdAt,
    required this.splits,
  });

  String get formattedAmount => '₹${amount.toStringAsFixed(0)}';

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    final paidBy = json['paidBy'] as Map<String, dynamic>? ?? {};
    return ExpenseModel(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      paidById: json['paidById'] as String,
      paidByName: paidBy['name'] as String? ?? '',
      splitType: json['splitType'] as String,
      amount: double.parse(json['amount'].toString()),
      description: json['description'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      splits: (json['splits'] as List<dynamic>? ?? [])
          .map((s) => ExpenseSplitModel.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}
