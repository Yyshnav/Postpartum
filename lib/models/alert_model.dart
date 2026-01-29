class Alert {
  final String id;
  final String type;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  Alert({
    required this.id,
    required this.type,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['_id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'General',
      message: json['message']?.toString() ?? '',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }
}
