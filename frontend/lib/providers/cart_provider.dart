import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  // セッション情報をローカルストレージに保存
  Future<void> setSessionInfo(
      String token, int tableId, String tableNumber) async {
    _sessionToken = token;
    _tableId = tableId;
    _tableNumber = tableNumber;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sessionToken', token);
    await prefs.setInt('tableId', tableId);
    await prefs.setString('tableNumber', tableNumber);

    notifyListeners();
  }

  // ローカルストレージからセッション情報を復元
  Future<bool> loadSessionInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('sessionToken');
    final tableId = prefs.getInt('tableId');
    final tableNumber = prefs.getString('tableNumber');

    if (token != null && tableId != null && tableNumber != null) {
      _sessionToken = token;
      _tableId = tableId;
      _tableNumber = tableNumber;
      notifyListeners();
      return true;
    }
    return false;
  }

  // セッション情報をクリア
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sessionToken');
    await prefs.remove('tableId');
    await prefs.remove('tableNumber');

    _sessionToken = null;
    _tableId = null;
    _tableNumber = null;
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
    clearSession();
  }
}
