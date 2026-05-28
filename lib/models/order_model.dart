class Order {
  final int id;
  final String orderNumber;
  final CustomerInfo customer;
  final VendorInfo vendor;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final String? specialInstructions;
  final DateTime? estimatedPickupTime;
  final DateTime? actualPickupTime;
  final int? rating;
  final String? review;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.vendor,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.specialInstructions,
    this.estimatedPickupTime,
    this.actualPickupTime,
    this.rating,
    this.review,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['order_number'],
      customer: CustomerInfo.fromJson(json['customer']),
      vendor: VendorInfo.fromJson(json['vendor']),
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      totalAmount: double.parse(json['total_amount_raw'].toString()),
      status: json['status'],
      specialInstructions: json['special_instructions'],
      estimatedPickupTime: json['estimated_pickup_time'] != null
          ? DateTime.parse(json['estimated_pickup_time'])
          : null,
      actualPickupTime: json['actual_pickup_time'] != null
          ? DateTime.parse(json['actual_pickup_time'])
          : null,
      rating: json['rating'],
      review: json['review'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  String getStatusDisplay() {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Accepted';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return 'Ready for Pickup';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'rejected':
        return 'Rejected';
      case 'noshow':
        return 'No Show';
      default:
        return status;
    }
  }
}

class CustomerInfo {
  final int id;
  final String name;
  final String phone;
  final String email;

  CustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    return CustomerInfo(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
    );
  }
}

class VendorInfo {
  final int id;
  final String name;
  final String? businessName;
  final String? address;
  final String phone;

  VendorInfo({
    required this.id,
    required this.name,
    this.businessName,
    this.address,
    required this.phone,
  });

  factory VendorInfo.fromJson(Map<String, dynamic> json) {
    return VendorInfo(
      id: json['id'],
      name: json['name'],
      businessName: json['business_name'],
      address: json['address'],
      phone: json['phone'],
    );
  }
}

class OrderItem {
  final int id;
  final int menuItemId;
  final String name;
  final double price;
  final int quantity;
  final Map<String, dynamic>? customizations;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    this.customizations,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      menuItemId: json['menu_item_id'],
      name: json['name'],
      price: double.parse(json['price'].toString()),
      quantity: json['quantity'],
      customizations: json['customizations'],
      subtotal: double.parse(json['subtotal'].toString()),
    );
  }
}
