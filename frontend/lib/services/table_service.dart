import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class TableService {
  Future<Map<String, dynamic>> validateQrCode(String token) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.validateQr),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'token': token}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Invalid QR code');
      }
    } catch (e) {
      throw Exception('Error validating QR code: $e');
    }
  }

  Future<Map<String, dynamic>> initSessionByTableId(int tableId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.initSession),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'tableId': tableId}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to initialize session');
      }
    } catch (e) {
      throw Exception('Error initializing session: $e');
    }
  }
}
