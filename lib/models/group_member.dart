class GroupMember {
  final String id;
  final String groupId;
  final String userId;
  final String role;
  final String joinedAt;

  GroupMember({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id'].toString(),
      groupId: json['groupId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      role: json['role']?.toString() ?? 'VIEWER',
      joinedAt: json['joinedAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'userId': userId,
      'role': role,
      'joinedAt': joinedAt,
    };
  }

  Map<String, dynamic> roleToJson() {
    return {
      'role':role,
    };
  }
}