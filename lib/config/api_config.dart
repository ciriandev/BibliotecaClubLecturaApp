/// URL base de la API de la biblioteca.
///
/// Por defecto apunta a `10.0.2.2`, que es el "localhost" del PC visto desde
/// el emulador de Android. Para un móvil real o para otro servidor:
///
///   flutter run --dart-define=API_URL=http://192.168.1.50:5067/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:5067/api',
  );
}
