class RoomMemberModel {
  final String id;
  final String roomId;
  final String userId;
  final String role; // 'ADMIN' | 'MEMBER'
  final DateTime joinedAt;
  final String name;
  final String? email;
  final String? avatarUrl;

  const RoomMemberModel({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.name,
    this.email,
    this.avatarUrl,
  });

  bool get isAdmin => role == 'ADMIN';
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomId': roomId,
    'userId': userId,
    'role': role,
    'joinedAt': joinedAt.toIso8601String(),
    'user': {
      'name': name,
      if (email != null) 'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    },
  };

  factory RoomMemberModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? {};
    return RoomMemberModel(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      userId: json['userId'] as String,
      role: json['role'] as String,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      name: user['name'] as String? ?? '',
      email: user['email'] as String?,
      avatarUrl: user['avatarUrl'] as String?,
    );
  }
}
