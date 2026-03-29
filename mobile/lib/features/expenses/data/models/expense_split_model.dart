class ExpenseSplitModel {
  final String id;
  final String expenseId;
  final String userId;
  final String userName;
  final double amount;

  const ExpenseSplitModel({
    required this.id,
    required this.expenseId,
    required this.userId,
    required this.userName,
    required this.amount,
  });

  factory ExpenseSplitModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? {};
    return ExpenseSplitModel(
      id: json['id'] as String,
      expenseId: json['expenseId'] as String,
      userId: json['userId'] as String,
      userName: user['name'] as String? ?? '',
      amount: double.parse(json['amount'].toString()),
    );
  }
}
