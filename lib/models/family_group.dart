class FamilyGroup {
  final String id;
  final String groupName;
  final String motherName;
  final DateTime birthDate;
  final String groupCode;
  final String adminId;
  final DateTime? createdAt;
  final List<GroupMember> members;
  final EmergencyContacts? emergencyContacts;

  FamilyGroup({
    required this.id,
    required this.groupName,
    required this.motherName,
    required this.birthDate,
    required this.groupCode,
    required this.adminId,
    this.createdAt,
    this.members = const [],
    this.emergencyContacts,
  });

  // Create FamilyGroup from JSON
  factory FamilyGroup.fromJson(Map<String, dynamic> json) {
    String? extractId(dynamic value) {
      if (value == null) return null;
      if (value is Map)
        return value['_id']?.toString() ?? value['id']?.toString();
      return value.toString();
    }

    return FamilyGroup(
      id: extractId(json['_id'] ?? json['id']) ?? '',
      groupName: json['groupName']?.toString() ?? '',
      motherName: json['motherName']?.toString() ?? '',
      birthDate: DateTime.tryParse(json['birthDate']?.toString() ?? '') ??
          DateTime.now(),
      groupCode: json['groupCode']?.toString() ?? '',
      adminId: extractId(json['adminId']) ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      members: json['members'] != null
          ? (json['members'] as List)
              .map((m) => GroupMember.fromJson(m))
              .toList()
          : [],
      emergencyContacts: json['emergencyContacts'] != null
          ? EmergencyContacts.fromJson(json['emergencyContacts'])
          : null,
    );
  }

  // Convert FamilyGroup to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupName': groupName,
      'motherName': motherName,
      'birthDate': birthDate.toIso8601String(),
      'groupCode': groupCode,
      'adminId': adminId,
      'createdAt': createdAt?.toIso8601String(),
      'members': members.map((m) => m.toJson()).toList(),
      'emergencyContacts': emergencyContacts?.toJson(),
    };
  }
}

class EmergencyContacts {
  final EmergencyContact partner;
  final EmergencyContact doctor;
  final EmergencyContact emergency;

  EmergencyContacts({
    required this.partner,
    required this.doctor,
    required this.emergency,
  });

  factory EmergencyContacts.fromJson(Map<String, dynamic> json) {
    return EmergencyContacts(
      partner: EmergencyContact.fromJson(json['partner'] ?? {}),
      doctor: EmergencyContact.fromJson(json['doctor'] ?? {}),
      emergency: EmergencyContact.fromJson(json['emergency'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partner': partner.toJson(),
      'doctor': doctor.toJson(),
      'emergency': emergency.toJson(),
    };
  }
}

class EmergencyContact {
  final String name;
  final String phone;

  EmergencyContact({
    required this.name,
    required this.phone,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
    };
  }
}

class GroupMember {
  final String userId;
  final String name;
  final String email;
  final String role;

  GroupMember({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    // Handle populated userId object or string
    String id = '';
    String name = '';
    String email = '';
    String role = json['role']?.toString() ?? 'member';

    if (json['userId'] is Map) {
      final userObj = json['userId'];
      id = userObj['_id']?.toString() ?? userObj['id']?.toString() ?? '';
      name = userObj['name']?.toString() ?? '';
      email = userObj['email']?.toString() ?? '';
    } else if (json['userId'] != null) {
      id = json['userId'].toString();
      // If name/email are at the top level instead of nested in userId
      name = json['name']?.toString() ?? '';
      email = json['email']?.toString() ?? '';
    }

    return GroupMember(
      userId: id,
      name: name,
      email: email,
      role: role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'role': role,
    };
  }
}
