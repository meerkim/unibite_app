import 'package:unibite3/models/message_model.dart';

class Chat {
  final int id;
  final int orderId;
  final String? orderNumber;
  final int customerId;
  final String customerName;
  final String? customerImage;
  final int vendorId;
  final String vendorName;
  final String? vendorImage;
  final List<Message> messages;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Chat({
    required this.id,
    required this.orderId,
    this.orderNumber,
    required this.customerId,
    required this.customerName,
    this.customerImage,
    required this.vendorId,
    required this.vendorName,
    this.vendorImage,
    required this.messages,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      orderId: json['order_id'],
      orderNumber: json['order_number'],
      customerId: json['customer']['id'],
      customerName: json['customer']['name'],
      customerImage: json['customer']['profile_image'],
      vendorId: json['vendor']['id'],
      vendorName: json['vendor']['name'],
      vendorImage: json['vendor']['profile_image'],
      messages: json['messages'] != null
          ? (json['messages'] as List).map((m) => Message.fromJson(m)).toList()
          : [],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  String getOtherPartyName(int currentUserId) {
    return currentUserId == customerId ? vendorName : customerName;
  }

  String? getOtherPartyImage(int currentUserId) {
    return currentUserId == customerId ? vendorImage : customerImage;
  }
}
