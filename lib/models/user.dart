class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? groupId;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.groupId,
    this.createdAt,
  });

  // Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    String? extractId(dynamic value) {
      if (value == null) return null;
      if (value is Map)
        return value['_id']?.toString() ?? value['id']?.toString();
      return value.toString();
    }

    return User(
      id: extractId(json['_id'] ?? json['id']) ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'familyMember',
      groupId: extractId(json['groupId']),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'groupId': groupId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
