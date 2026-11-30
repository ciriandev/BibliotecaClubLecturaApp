import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/prestamo.dart';

class PrestamoService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<Prestamo>> fetchPrestamos() async {
    final response = await http.get(Uri.parse('$baseUrl/prestamos'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load prestamos');
    }
    final List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
    return jsonResponse.map((data) => Prestamo.fromJson(data)).toList();
  }

  Future<void> addPrestamo(Prestamo prestamo) async {
    final response = await http.post(
      Uri.parse('$baseUrl/prestamos'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(prestamo.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add prestamo: ${response.body}');
    }
  }
}
