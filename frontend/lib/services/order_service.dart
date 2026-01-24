import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class OrderService {
  Future<Order> createOrder({
    required String sessionToken,
    required List<CartItem> items,
    String? customerNote,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.orders),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'sessionToken': sessionToken,
          'items': items.map((item) => item.toJson()).toList(),
          'customerNote': customerNote,
        }),
      );

      if (response.statusCode == 201) {
        return Order.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to create order');
      }
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  Future<Order> getOrder(int orderId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.order(orderId)),
      );

      if (response.statusCode == 200) {
        return Order.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load order');
      }
    } catch (e) {
      throw Exception('Error fetching order: $e');
    }
  }

  Future<List<Order>> getOrdersByTable(int tableId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.ordersByTable(tableId)),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((order) => Order.fromJson(order)).toList();
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      throw Exception('Error fetching orders: $e');
    }
  }
}
