import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:bibliotecaclublecturaapp/models/disponibilidad.dart';
import 'package:bibliotecaclublecturaapp/models/prestamo.dart';
import 'package:bibliotecaclublecturaapp/services/api_exception.dart';
import 'package:bibliotecaclublecturaapp/services/libro_service.dart';
import 'package:bibliotecaclublecturaapp/services/prestamo_service.dart';
import 'package:bibliotecaclublecturaapp/widget/comunes.dart';

/// Tests de la parte de stock de la app. No necesitan la API real: un
/// MockClient responde lo que le digamos, igual que haría el servidor.
void main() {
  group('Disponibilidad', () {
    test('se lee del JSON que devuelve la API', () {
      final d = Disponibilidad.fromJson(
          {'librosId': 7, 'total': 3, 'prestados': 1, 'disponibles': 2});

      expect(d.librosId, 7);
      expect(d.total, 3);
      expect(d.prestados, 1);
      expect(d.disponibles, 2);
      expect(d.agotado, isFalse);
    });

    test('está agotado cuando no quedan ejemplares libres', () {
      const d =
          Disponibilidad(librosId: 1, total: 2, prestados: 2, disponibles: 0);
      expect(d.agotado, isTrue);
    });
  });

  group('LibroService.fetchDisponibilidad', () {
    test('pide /libros/{id}/disponibilidad y devuelve el resultado', () async {
      late Uri pedida;
      final cliente = MockClient((request) async {
        pedida = request.url;
        return http.Response(
            jsonEncode(
                {'librosId': 5, 'total': 4, 'prestados': 3, 'disponibles': 1}),
            200);
      });

      final d = await LibroService(client: cliente).fetchDisponibilidad(5);

      expect(pedida.path, endsWith('/libros/5/disponibilidad'));
      expect(d.disponibles, 1);
    });
  });

  group('PrestamoService', () {
    final prestamo = Prestamo(
      prestadosId: 9,
      librosId: 1,
      usuariosId: 2,
      fechaPrestamo: DateTime(2026, 12, 1),
    );

    test('un 409 se convierte en ApiException con el mensaje de la API',
        () async {
      final cliente = MockClient((_) async => http.Response.bytes(
            utf8.encode('No quedan ejemplares disponibles de «Rayuela».'),
            409,
            headers: {'content-type': 'text/plain; charset=utf-8'},
          ));

      expect(
        () => PrestamoService(client: cliente).addPrestamo(prestamo),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.mensaje, 'mensaje',
                'No quedan ejemplares disponibles de «Rayuela».')),
      );
    });

    test('devolver envía un PUT con estado Devuelto y fecha de devolución',
        () async {
      late http.Request enviada;
      final cliente = MockClient((request) async {
        enviada = request;
        return http.Response('', 204);
      });

      await PrestamoService(client: cliente)
          .devolverPrestamo(prestamo, fecha: DateTime(2026, 12, 14));

      final cuerpo = jsonDecode(enviada.body) as Map<String, dynamic>;
      expect(enviada.method, 'PUT');
      expect(enviada.url.path, endsWith('/prestamos/9'));
      expect(cuerpo['estado'], 'Devuelto');
      expect(cuerpo['fechaDevolucion'], startsWith('2026-12-14'));
      expect(cuerpo['librosId'], 1);
    });
  });

  group('EjemplaresChip', () {
    Disponibilidad d(int total, int prestados) => Disponibilidad(
        librosId: 1,
        total: total,
        prestados: prestados,
        disponibles: total - prestados);

    test('describe los ejemplares libres', () {
      expect(EjemplaresChip.texto(d(3, 1)), '2 de 3 disponibles');
      expect(EjemplaresChip.texto(d(3, 2)), '1 de 3 disponible');
      expect(EjemplaresChip.texto(d(2, 2)), 'Todos prestados');
      expect(EjemplaresChip.texto(d(0, 0)), 'Sin ejemplares');
    });

    testWidgets('se pinta con el texto de la disponibilidad', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: EjemplaresChip(disponibilidad: d(4, 1))),
      ));
      expect(find.text('3 de 4 disponibles'), findsOneWidget);
    });
  });
}
