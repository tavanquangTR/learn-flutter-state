import 'menu_item.dart';

class CartItem {
  final MenuItem menuItem;
  int quantity;
  String? specialRequest;

  CartItem({
    required this.menuItem,
    this.quantity = 1,
    this.specialRequest,
  });

  double get totalPrice => menuItem.price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItem.id,
      'quantity': quantity,
      'specialRequest': specialRequest,
    };
  }
}
