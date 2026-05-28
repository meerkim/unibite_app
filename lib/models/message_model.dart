class Message {
  final int id;
  final int senderId;
  final String senderRole;
  final String? senderName;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String timeAgo;

  Message({
    required this.id,
    required this.senderId,
    required this.senderRole,
    this.senderName,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.timeAgo,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['sender_id'],
      senderRole: json['sender_role'],
      senderName: json['sender_name'],
      message: json['message'],
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      timeAgo: json['time_ago'] ?? '',
    );
  }
}
