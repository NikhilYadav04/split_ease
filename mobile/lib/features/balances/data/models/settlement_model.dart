class SettlementModel {
  final String fromUserId;
  final String fromName;
  final String toUserId;
  final String toName;
  final double amount;

  const SettlementModel({
    required this.fromUserId,
    required this.fromName,
    required this.toUserId,
    required this.toName,
    required this.amount,
  });

  factory SettlementModel.fromJson(Map<String, dynamic> json) {
    return SettlementModel(
      fromUserId: json['fromUserId'] as String,
      fromName: json['fromName'] as String? ?? '',
      toUserId: json['toUserId'] as String,
      toName: json['toName'] as String? ?? '',
      amount: (json['amount'] as num).toDouble(),
    );
  }

  String get key => '${fromUserId}_$toUserId';
  String get formattedAmount => '₹${amount.toStringAsFixed(0)}';
}
