import 'package:flutter/material.dart';
import 'package:unibite3/models/order_model.dart';
import 'package:unibite3/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  Order? _currentOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get active orders
  List<Order> get activeOrders {
    return _orders.where((order) {
      return ['pending', 'accepted', 'preparing', 'ready']
          .contains(order.status);
    }).toList();
  }

  // Get completed orders
  List<Order> get completedOrders {
    return _orders.where((order) => order.status == 'completed').toList();
  }

  // Fetch customer orders
  Future<void> fetchCustomerOrders({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await OrderService.getCustomerOrders(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch vendor orders
  Future<void> fetchVendorOrders({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await OrderService.getVendorOrders(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Place order
  Future<bool> placeOrder(Map<String, dynamic> orderData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentOrder = await OrderService.placeOrder(orderData);
      _orders.insert(0, _currentOrder!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Cancel order
  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    try {
      final updatedOrder =
          await OrderService.cancelOrder(orderId, reason: reason);
      _updateOrderInList(updatedOrder);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Rate order
  Future<bool> rateOrder(int orderId, int rating, {String? review}) async {
    try {
      final updatedOrder =
          await OrderService.rateOrder(orderId, rating, review: review);
      _updateOrderInList(updatedOrder);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Accept order (Vendor)
  Future<bool> acceptOrder(int orderId) async {
    try {
      final updatedOrder = await OrderService.acceptOrder(orderId);
      _updateOrderInList(updatedOrder);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Reject order (Vendor)
  Future<bool> rejectOrder(int orderId, String reason) async {
    try {
      final updatedOrder = await OrderService.rejectOrder(orderId, reason);
      _updateOrderInList(updatedOrder);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Update order status (Vendor)
  Future<bool> updateOrderStatus(
    int orderId,
    String status, {
    String? note,
    DateTime? estimatedPickupTime,
  }) async {
    try {
      final updatedOrder = await OrderService.updateOrderStatus(
        orderId,
        status,
        note: note,
        estimatedPickupTime: estimatedPickupTime,
      );
      _updateOrderInList(updatedOrder);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Update order in list
  void _updateOrderInList(Order updatedOrder) {
    final index = _orders.indexWhere((order) => order.id == updatedOrder.id);
    if (index != -1) {
      _orders[index] = updatedOrder;
      if (_currentOrder?.id == updatedOrder.id) {
        _currentOrder = updatedOrder;
      }
      notifyListeners();
    }
  }

  // Set current order
  void setCurrentOrder(Order order) {
    _currentOrder = order;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
