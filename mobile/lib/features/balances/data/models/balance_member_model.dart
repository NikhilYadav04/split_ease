class BalanceMemberModel {
  final String userId;
  final String name;
  final double paid;
  final double owed;
  final double net;

  const BalanceMemberModel({
    required this.userId,
    required this.name,
    required this.paid,
    required this.owed,
    required this.net,
  });

  factory BalanceMemberModel.fromJson(Map<String, dynamic> json) {
    return BalanceMemberModel(
      userId: json['userId'] as String,
      name: json['name'] as String? ?? '',
      paid: (json['paid'] as num).toDouble(),
      owed: (json['owed'] as num).toDouble(),
      net: (json['net'] as num).toDouble(),
    );
  }

  String get formattedNet => '₹${net.abs().toStringAsFixed(0)}';
  bool get owesYou => net > 0;
}
