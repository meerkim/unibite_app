import 'package:flutter/material.dart';
import 'package:unibite3/models/menu_item_model.dart';

class CartItem {
  final MenuItem menuItem;
  int quantity;
  Map<String, String>? customizations;

  CartItem({
    required this.menuItem,
    this.quantity = 1,
    this.customizations,
  });

  double get subtotal => menuItem.price * quantity;
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};
  int? _vendorId;

  Map<int, CartItem> get items => _items;
  int get itemCount => _items.length;
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  bool get isEmpty => _items.isEmpty;
  int? get vendorId => _vendorId;

  // Add item to cart
  void addItem(MenuItem menuItem, {Map<String, String>? customizations}) {
    // Check if cart is empty or from same vendor
    if (_vendorId != null && _vendorId != menuItem.vendorId) {
      throw Exception(
          'You can only order from one vendor at a time. Please clear your cart first.');
    }

    if (_items.containsKey(menuItem.id)) {
      // Increase quantity
      _items[menuItem.id]!.quantity++;
    } else {
      // Add new item
      _items[menuItem.id] = CartItem(
        menuItem: menuItem,
        quantity: 1,
        customizations: customizations,
      );
    }

    _vendorId = menuItem.vendorId;
    notifyListeners();
  }

  // Remove item from cart
  void removeItem(int menuItemId) {
    _items.remove(menuItemId);

    if (_items.isEmpty) {
      _vendorId = null;
    }

    notifyListeners();
  }

  // Update quantity
  void updateQuantity(int menuItemId, int quantity) {
    if (_items.containsKey(menuItemId)) {
      if (quantity <= 0) {
        removeItem(menuItemId);
      } else {
        _items[menuItemId]!.quantity = quantity;
        notifyListeners();
      }
    }
  }

  // Increase quantity
  void incrementQuantity(int menuItemId) {
    if (_items.containsKey(menuItemId)) {
      _items[menuItemId]!.quantity++;
      notifyListeners();
    }
  }

  // Decrease quantity
  void decrementQuantity(int menuItemId) {
    if (_items.containsKey(menuItemId)) {
      if (_items[menuItemId]!.quantity > 1) {
        _items[menuItemId]!.quantity--;
      } else {
        removeItem(menuItemId);
      }
      notifyListeners();
    }
  }

  // Clear cart
  void clear() {
    _items.clear();
    _vendorId = null;
    notifyListeners();
  }

  // Get cart items as order data
  List<Map<String, dynamic>> getOrderItems() {
    return _items.values.map((item) {
      return {
        'menu_item_id': item.menuItem.id,
        'quantity': item.quantity,
        'customizations': item.customizations,
      };
    }).toList();
  }
}
