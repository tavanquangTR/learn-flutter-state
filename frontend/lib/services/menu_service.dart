import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/menu_item.dart';

class MenuService {
  Future<List<MenuItem>> getAvailableMenuItems() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.menu}?available=true'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => MenuItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load menu items');
      }
    } catch (e) {
      throw Exception('Error fetching menu: $e');
    }
  }

  Future<MenuItem> getMenuItem(int id) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.menuItem(id)),
      );

      if (response.statusCode == 200) {
        return MenuItem.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load menu item');
      }
    } catch (e) {
      throw Exception('Error fetching menu item: $e');
    }
  }

  Future<List<MenuItem>> getMenuItemsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.menu}/category/$category'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => MenuItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load menu items by category');
      }
    } catch (e) {
      throw Exception('Error fetching menu by category: $e');
    }
  }
}
