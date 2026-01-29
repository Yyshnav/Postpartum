class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String groupId;
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.groupId,
    required this.content,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // Helper to safely extract String
    String str(dynamic val, {String defaultVal = ""}) =>
        (val?.toString() ?? defaultVal);

    // Handle populated senderId object or raw ID
    final sender = json['senderId'];
    String sName = str(json['senderName'], defaultVal: "Unknown");
    String sRole = str(json['senderRole'], defaultVal: "N/A");
    String sId = "";

    if (sender is Map) {
      sId = str(sender['id'] ?? sender['_id']);
      if (sName == "Unknown")
        sName = str(sender['name'], defaultVal: "Unknown");
      if (sRole == "N/A") sRole = str(sender['role'], defaultVal: "N/A");
    } else if (sender != null) {
      sId = sender.toString();
    }

    // Handle content key (could be 'content' or 'message')
    String msgContent = str(json['content'] ?? json['message']);

    // Handle timestamp key (could be 'timestamp' or 'createdAt')
    DateTime time;
    try {
      if (json['timestamp'] != null) {
        time = DateTime.parse(json['timestamp'].toString());
      } else if (json['createdAt'] != null) {
        time = DateTime.parse(json['createdAt'].toString());
      } else {
        time = DateTime.now();
      }
    } catch (_) {
      time = DateTime.now();
    }

    return ChatMessage(
      id: str(json['id'] ?? json['_id']),
      senderId: sId,
      senderName: sName,
      senderRole: sRole,
      groupId: str(json['groupId']),
      content: msgContent,
      timestamp: time,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'groupId': groupId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
