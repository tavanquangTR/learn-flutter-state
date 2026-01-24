import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  String? _sessionToken;
  int? _tableId;
  String? _tableNumber;

  List<CartItem> get items => _items;
  String? get sessionToken => _sessionToken;
  int? get tableId => _tableId;
  String? get tableNumber => _tableNumber;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  void setSessionInfo(String token, int tableId, String tableNumber) {
    _sessionToken = token;
    _tableId = tableId;
    _tableNumber = tableNumber;
    notifyListeners();
  }

  void addItem(MenuItem menuItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.menuItem.id == menuItem.id,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem));
    }
    notifyListeners();
  }

  void removeItem(int menuItemId) {
    _items.removeWhere((item) => item.menuItem.id == menuItemId);
    notifyListeners();
  }

  void updateQuantity(int menuItemId, int quantity) {
    final index = _items.indexWhere(
      (item) => item.menuItem.id == menuItemId,
    );

    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void updateSpecialRequest(int menuItemId, String? request) {
    final index = _items.indexWhere(
      (item) => item.menuItem.id == menuItemId,
    );

    if (index >= 0) {
      _items[index].specialRequest = request;
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void clearAll() {
    _items.clear();
    _sessionToken = null;
    _tableId = null;
    _tableNumber = null;
    notifyListeners();
  }
}
