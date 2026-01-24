class Order {
  final int id;
  final String orderNumber;
  final String status;
  final double totalAmount;
  final String? customerNote;
  final List<OrderItemDetail> items;
  final DateTime createdAt;
  final String tableNumber;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalAmount,
    this.customerNote,
    required this.items,
    required this.createdAt,
    required this.tableNumber,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['orderNumber'],
      status: json['status'],
      totalAmount: double.parse(json['totalAmount'].toString()),
      customerNote: json['customerNote'],
      items: (json['items'] as List)
          .map((item) => OrderItemDetail.fromJson(item))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      tableNumber: json['table']['tableNumber'],
    );
  }
}

class OrderItemDetail {
  final int id;
  final String menuItemName;
  final int quantity;
  final double price;
  final String? specialRequest;

  OrderItemDetail({
    required this.id,
    required this.menuItemName,
    required this.quantity,
    required this.price,
    this.specialRequest,
  });

  factory OrderItemDetail.fromJson(Map<String, dynamic> json) {
    return OrderItemDetail(
      id: json['id'],
      menuItemName: json['menuItem']['name'],
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
      specialRequest: json['specialRequest'],
    );
  }
}
