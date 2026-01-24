class ApiConfig {
  static const String baseUrl = 'http://localhost:8080/api';

  // Table endpoints
  static const String validateQr = '$baseUrl/tables/validate-qr';
  static const String initSession = '$baseUrl/tables/init-session';

  // Menu endpoints
  static const String menu = '$baseUrl/menu';
  static String menuItem(int id) => '$menu/$id';

  // Order endpoints
  static const String orders = '$baseUrl/orders';
  static String order(int id) => '$orders/$id';
  static String ordersByTable(int tableId) => '$orders/table/$tableId';
}
