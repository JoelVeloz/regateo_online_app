import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/merchant.dart';

class MerchantService {
  static const String _baseUrl = 'https://api.regateo.online';

  Future<List<Merchant>> searchMerchants(String query) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/public/merchants?productName=${Uri.encodeComponent(query)}',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Merchant.fromJson(json)).toList();
      } else {
        throw Exception('Error al buscar comerciantes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
