class ApiConfig {
  // Base URL - Update with your Laravel API URL
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';
  static const String updateFcmToken = '/auth/update-fcm-token';

  // Customer Endpoints
  static const String vendors = '/vendors';
  static const String vendorDetail = '/vendors/{id}';
  static const String vendorMenu = '/vendors/{id}/menu';
  static const String placeOrder = '/customer/orders';
  static const String customerOrders = '/customer/orders';
  static const String cancelOrder = '/customer/orders/{id}/cancel';
  static const String rateOrder = '/customer/orders/{id}/rate';

  // Vendor Endpoints
  static const String vendorDashboard = '/vendor/dashboard';
  static const String vendorOrders = '/vendor/orders';
  static const String acceptOrder = '/vendor/orders/{id}/accept';
  static const String rejectOrder = '/vendor/orders/{id}/reject';
  static const String updateOrderStatus = '/vendor/orders/{id}/update-status';
  static const String menuItems = '/vendor/menu';
  static const String createMenuItem = '/vendor/menu';
  static const String updateMenuItem = '/vendor/menu/{id}';
  static const String deleteMenuItem = '/vendor/menu/{id}';

  // Chat Endpoints
  static const String chatByOrder = '/chat/order/{orderId}';
  static const String sendMessage = '/chat/send';
  static const String markAsRead = '/chat/{chatId}/mark-read';

  // Headers
  static Map<String, String> headers(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
