class Task {
  final String id;
  final String title;
  final String? description;
  final String? assignedTo;
  final String createdBy;
  final String groupId;
  final String status;
  final String priority;
  final DateTime? dueDate;
  final String category;
  final String type;
  final int frequency;
  final List<String> times;
  final int durationDays;
  final String? startDate;
  final List<int> daysOfWeek;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.assignedTo,
    required this.createdBy,
    required this.groupId,
    required this.status,
    required this.priority,
    this.dueDate,
    this.category = 'General',
    this.type = 'one-time',
    this.frequency = 1,
    this.times = const [],
    this.durationDays = 1,
    this.startDate,
    this.daysOfWeek = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    // Helper to extract ID from either a String or a populated Map
    String? extractId(dynamic value) {
      if (value == null) return null;
      if (value is Map)
        return value['_id']?.toString() ?? value['id']?.toString();
      return value.toString();
    }

    return Task(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      assignedTo: extractId(json['assignedTo']),
      createdBy: extractId(json['createdBy']) ?? '',
      groupId: json['groupId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      priority: json['priority']?.toString() ?? 'medium',
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
      category: json['category']?.toString() ?? 'General',
      type: json['type']?.toString() ?? 'one-time',
      frequency: int.tryParse(json['frequency']?.toString() ?? '1') ?? 1,
      times: (json['times'] as List?)?.map((e) => e.toString()).toList() ?? [],
      durationDays: int.tryParse(json['durationDays']?.toString() ?? '1') ?? 1,
      startDate: json['startDate']?.toString(),
      daysOfWeek: (json['daysOfWeek'] as List?)
              ?.map((e) => int.tryParse(e.toString()) ?? 0)
              .where((e) => e != 0)
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'createdBy': createdBy,
      'groupId': groupId,
      'status': status,
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
      'category': category,
      'type': type,
      'frequency': frequency,
      'times': times,
      'durationDays': durationDays,
      'startDate': startDate,
      'daysOfWeek': daysOfWeek,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
