import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración de la API leída desde variables de entorno (.env).
///
/// La URL base NO se escribe fija en el código: se define en el archivo
/// `.env` (que no se versiona) para que cada integrante o cada equipo
/// pueda apuntar a su propio backend sin tocar el código fuente.
///
/// Valores típicos según el destino de ejecución:
///   - Emulador Android  -> http://10.0.2.2:8000/api
///     (10.0.2.2 es el alias que el emulador usa para el localhost de la
///      máquina anfitriona; 127.0.0.1 dentro del emulador se refiere al
///      propio emulador, no a la PC donde corre `php artisan serve`)
///   - Dispositivo físico -> http://<IP-LAN-de-la-PC>:8000/api
///   - Emulador iOS       -> http://localhost:8000/api
class ApiConfig {
  /// URL base de la API. El valor por defecto corresponde al emulador
  /// Android para que la app no falle si el .env no se cargó.
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8000/api';

  /// Credenciales de prueba para obtener el token JWT durante la demo.
  static String get demoEmail => dotenv.env['API_DEMO_EMAIL'] ?? '';

  static String get demoPassword => dotenv.env['API_DEMO_PASSWORD'] ?? '';

  /// Tiempo máximo de espera de las peticiones HTTP.
  static Duration get timeout => const Duration(seconds: 10);
}
