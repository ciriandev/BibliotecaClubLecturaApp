import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error devuelto por la API, con el mensaje listo para enseñar al usuario.
///
/// Por ejemplo, un `409 Conflict` al prestar un libro sin ejemplares trae
/// «No quedan ejemplares disponibles de …».
class ApiException implements Exception {
  final int statusCode;
  final String mensaje;

  const ApiException(this.statusCode, this.mensaje);

  /// Construye la excepción a partir de una respuesta de error de la API.
  factory ApiException.desde(http.Response response, String porDefecto) {
    return ApiException(
        response.statusCode, _leerMensaje(response) ?? porDefecto);
  }

  static String? _leerMensaje(http.Response response) {
    final cuerpo = utf8.decode(response.bodyBytes).trim();
    if (cuerpo.isEmpty) return null;

    try {
      final json = jsonDecode(cuerpo);
      if (json is String) return json; // "texto" en formato JSON
      if (json is Map) {
        // Errores de validación de ASP.NET (ProblemDetails)
        return (json['detail'] ?? json['title'])?.toString();
      }
    } on FormatException {
      return cuerpo; // texto plano, como devuelve Conflict("...")
    }
    return null;
  }

  @override
  String toString() => 'ApiException($statusCode): $mensaje';
}
