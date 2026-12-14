import 'package:flutter/material.dart';

import '../models/disponibilidad.dart';
import '../services/api_exception.dart';

/// Mensaje centrado con icono para estados vacíos o de error.
class EstadoVista extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final VoidCallback? onReintentar;

  const EstadoVista({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.onReintentar,
  });

  /// Vista para cuando la API no responde.
  factory EstadoVista.error({Key? key, VoidCallback? onReintentar}) {
    return EstadoVista(
      key: key,
      icono: Icons.cloud_off_rounded,
      titulo: 'No se pudo conectar',
      mensaje: 'Comprueba que la API está en marcha y vuelve a intentarlo.',
      onReintentar: onReintentar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 40, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(titulo, style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              mensaje,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (onReintentar != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: onReintentar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Portada de un libro desde OpenLibrary, con un marcador de posición
/// si el ISBN no tiene portada.
class PortadaLibro extends StatelessWidget {
  final String isbn;
  final double width;
  final double height;
  final double radius;

  const PortadaLibro({
    super.key,
    required this.isbn,
    this.width = 56,
    this.height = 84,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      color: scheme.secondaryContainer,
      child: Icon(
        Icons.menu_book_rounded,
        color: scheme.onSecondaryContainer,
        size: width * 0.45,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        // default=false hace que OpenLibrary devuelva 404 si no hay portada
        'https://covers.openlibrary.org/b/isbn/$isbn-M.jpg?default=false',
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : placeholder,
      ),
    );
  }
}

/// Formatea una fecha como dd/mm/aaaa sin dependencias extra.
String formatearFecha(DateTime fecha) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year}';
}

/// Etiqueta con los ejemplares libres de un libro: «2 de 3 disponibles»,
/// «Todos prestados» o «Sin ejemplares».
class EjemplaresChip extends StatelessWidget {
  final Disponibilidad disponibilidad;

  const EjemplaresChip({super.key, required this.disponibilidad});

  static String texto(Disponibilidad d) {
    if (d.total <= 0) return 'Sin ejemplares';
    if (d.agotado) return 'Todos prestados';
    return '${d.disponibles} de ${d.total} '
        '${d.disponibles == 1 ? 'disponible' : 'disponibles'}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final agotado = disponibilidad.agotado;
    final fondo = agotado ? scheme.errorContainer : scheme.primaryContainer;
    final color = agotado ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        texto(disponibilidad),
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Muestra el mensaje de un error de la API (o uno genérico) en un SnackBar.
void mostrarError(BuildContext context, Object error, String porDefecto) {
  final mensaje = error is ApiException ? error.mensaje : porDefecto;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
}
