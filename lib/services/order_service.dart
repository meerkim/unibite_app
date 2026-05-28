import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/models/order_model.dart';
import 'package:unibite3/services/api_service.dart';

class OrderService {
  // Place Order (Customer)
  static Future<Order> placeOrder(Map<String, dynamic> orderData) async {
    final response = await ApiService.post(ApiConfig.placeOrder, orderData);

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to place order');
  }

  // Get Customer Orders
  static Future<List<Order>> getCustomerOrders({String? status}) async {
    String endpoint = ApiConfig.customerOrders;
    if (status != null) {
      endpoint += '?status=$status';
    }

    final response = await ApiService.get(endpoint);

    if (response['success']) {
      return (response['data'] as List)
          .map((order) => Order.fromJson(order))
          .toList();
    }

    throw Exception(response['message'] ?? 'Failed to fetch orders');
  }

  // Get Vendor Orders
  static Future<List<Order>> getVendorOrders({String? status}) async {
    String endpoint = ApiConfig.vendorOrders;
    if (status != null) {
      endpoint += '?status=$status';
    }

    final response = await ApiService.get(endpoint);

    if (response['success']) {
      return (response['data'] as List)
          .map((order) => Order.fromJson(order))
          .toList();
    }

    throw Exception(response['message'] ?? 'Failed to fetch orders');
  }

  // Get Order Details
  static Future<Order> getOrderDetails(int orderId,
      {bool isVendor = false}) async {
    String endpoint = isVendor
        ? ApiConfig.vendorOrders + '/$orderId'
        : ApiConfig.customerOrders + '/$orderId';

    final response = await ApiService.get(endpoint);

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to fetch order details');
  }

  // Cancel Order (Customer)
  static Future<Order> cancelOrder(int orderId, {String? reason}) async {
    final endpoint =
        ApiConfig.cancelOrder.replaceAll('{id}', orderId.toString());

    final response = await ApiService.post(endpoint, {
      if (reason != null) 'reason': reason,
    });

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to cancel order');
  }

  // Rate Order (Customer)
  static Future<Order> rateOrder(int orderId, int rating,
      {String? review}) async {
    final endpoint = ApiConfig.rateOrder.replaceAll('{id}', orderId.toString());

    final response = await ApiService.post(endpoint, {
      'rating': rating,
      if (review != null && review.isNotEmpty) 'review': review,
    });

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to rate order');
  }

  // Accept Order (Vendor)
  static Future<Order> acceptOrder(int orderId) async {
    final endpoint =
        ApiConfig.acceptOrder.replaceAll('{id}', orderId.toString());

    final response = await ApiService.post(endpoint, {});

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to accept order');
  }

  // Reject Order (Vendor)
  static Future<Order> rejectOrder(int orderId, String reason) async {
    final endpoint =
        ApiConfig.rejectOrder.replaceAll('{id}', orderId.toString());

    final response = await ApiService.post(endpoint, {
      'reason': reason,
    });

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to reject order');
  }

  // Update Order Status (Vendor)
  static Future<Order> updateOrderStatus(
    int orderId,
    String status, {
    String? note,
    DateTime? estimatedPickupTime,
  }) async {
    final endpoint =
        ApiConfig.updateOrderStatus.replaceAll('{id}', orderId.toString());

    final response = await ApiService.post(endpoint, {
      'status': status,
      if (note != null) 'note': note,
      if (estimatedPickupTime != null)
        'estimated_pickup_time': estimatedPickupTime.toIso8601String(),
    });

    if (response['success']) {
      return Order.fromJson(response['data']);
    }

    throw Exception(response['message'] ?? 'Failed to update order status');
  }
}
