import 'package:get/get.dart';
import '../../../expenses/data/models/expense_model.dart';

class ActivityItemModel {
  final ExpenseModel expense;
  final String roomName;
  final String? myUserId;

  const ActivityItemModel({
    required this.expense,
    required this.roomName,
    this.myUserId,
  });

  String get name => expense.name;
  String get category => expense.category;
  DateTime get timestamp => expense.timestamp;

  bool get isPaidByMe => myUserId != null && expense.paidById == myUserId;

  String get subtitle =>
      '$roomName · Paid by ${isPaidByMe ? "You" : expense.paidByName}';

  bool get isPositive => !isPaidByMe;

  String get displayAmount {
    if (isPaidByMe) {
      return '-₹${expense.amount.toStringAsFixed(0)}';
    }
    final split = expense.splits.firstWhereOrNull((s) => s.userId == myUserId);
    final amt = split?.amount ??
        (expense.splits.isNotEmpty
            ? expense.amount / expense.splits.length
            : expense.amount);
    return '+₹${amt.toStringAsFixed(0)}';
  }

  String get status => isPaidByMe ? 'PENDING' : 'SETTLE UP';
}
