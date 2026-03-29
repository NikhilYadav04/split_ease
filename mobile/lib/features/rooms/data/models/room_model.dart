import 'room_member_model.dart';

class RoomModel {
  final String id;
  final String name;
  final String? description;
  final String code;
  final String? inviteToken;
  final bool isTrip;
  final String createdBy;
  final DateTime createdAt;
  final List<RoomMemberModel> members;
  final int expenseCount;

  const RoomModel({
    required this.id,
    required this.name,
    this.description,
    required this.code,
    this.inviteToken,
    required this.isTrip,
    required this.createdBy,
    required this.createdAt,
    required this.members,
    required this.expenseCount,
  });

  /// Derived category for UI display (backend has no category field on Room).
  /// isTrip → TRAVEL, else OTHER.
  String get category => isTrip ? 'TRAVEL' : 'OTHER';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (description != null) 'description': description,
    'code': code,
    if (inviteToken != null) 'inviteToken': inviteToken,
    'isTrip': isTrip,
    'createdBy': createdBy,
    'createdAt': createdAt.toIso8601String(),
    'members': members.map((m) => m.toJson()).toList(),
    '_count': {'expenses': expenseCount},
  };

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'] as List? ?? [];
    final count = json['_count'] as Map<String, dynamic>?;

    return RoomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      code: json['code'] as String,
      inviteToken: json['inviteToken'] as String?,
      isTrip: json['isTrip'] as bool? ?? false,
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      members: rawMembers
          .map((m) => RoomMemberModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      expenseCount: count?['expenses'] as int? ?? 0,
    );
  }
}
