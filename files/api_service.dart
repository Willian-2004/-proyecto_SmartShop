import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Resultado de una llamada a la API, con la información que se muestra
/// en pantalla durante la demostración del video (código HTTP, tiempo de
/// respuesta y cuerpo recibido).
class ResultadoApi {
  ResultadoApi({
    required this.ok,
    required this.codigo,
    required this.milisegundos,
    required this.cuerpo,
    this.detalle,
  });

  final bool ok;
  final int codigo;
  final int milisegundos;
  final String cuerpo;
  final String? detalle;
}

class ApiService {
  String? _token;

  /// Endpoint público de verificación. Si en el backend no existe,
  /// se puede agregar en routes/api.php (ver README).
  Future<ResultadoApi> ping() async {
    return _peticion(
      metodo: 'GET',
      ruta: '/ping',
      autenticada: false,
    );
  }

  /// Autenticación JWT contra el backend propio. Guarda el token para
  /// las siguientes peticiones protegidas.
  Future<ResultadoApi> login() async {
    final resultado = await _peticion(
      metodo: 'POST',
      ruta: '/login',
      autenticada: false,
      cuerpo: {
        'email': ApiConfig.demoEmail,
        'password': ApiConfig.demoPassword,
      },
    );

    if (resultado.ok) {
      try {
        final json = jsonDecode(resultado.cuerpo) as Map<String, dynamic>;
        // Se contemplan las dos claves más comunes según cómo devuelva
        // el token el AuthController (ajustar si tu API usa otra).
        _token = (json['access_token'] ?? json['token']) as String?;
      } catch (_) {
        _token = null;
      }
    }

    return resultado;
  }

  /// Endpoint protegido del proyecto integrador: listado paginado de
  /// productos del inventario de GestorShop.
  Future<ResultadoApi> productos() async {
    if (_token == null) {
      final auth = await login();
      if (!auth.ok || _token == null) {
        return ResultadoApi(
          ok: false,
          codigo: auth.codigo,
          milisegundos: auth.milisegundos,
          cuerpo: auth.cuerpo,
          detalle: 'No se pudo obtener el token JWT antes de pedir productos.',
        );
      }
    }

    return _peticion(
      metodo: 'GET',
      ruta: '/productos',
      autenticada: true,
    );
  }

  Future<ResultadoApi> _peticion({
    required String metodo,
    required String ruta,
    required bool autenticada,
    Map<String, dynamic>? cuerpo,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$ruta');
    final cronometro = Stopwatch()..start();

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (autenticada && _token != null) 'Authorization': 'Bearer $_token',
    };

    try {
      final http.Response respuesta;

      if (metodo == 'POST') {
        respuesta = await http
            .post(uri, headers: headers, body: jsonEncode(cuerpo ?? {}))
            .timeout(ApiConfig.timeout);
      } else {
        respuesta = await http
            .get(uri, headers: headers)
            .timeout(ApiConfig.timeout);
      }

      cronometro.stop();

      return ResultadoApi(
        ok: respuesta.statusCode >= 200 && respuesta.statusCode < 300,
        codigo: respuesta.statusCode,
        milisegundos: cronometro.elapsedMilliseconds,
        cuerpo: _formatear(respuesta.body),
      );
    } catch (e) {
      cronometro.stop();

      return ResultadoApi(
        ok: false,
        codigo: 0,
        milisegundos: cronometro.elapsedMilliseconds,
        cuerpo: '',
        detalle: 'Fallo de red: $e\nURL usada: $uri',
      );
    }
  }

  /// Deja el JSON indentado para que se lea bien en la pantalla del
  /// emulador durante la grabación.
  String _formatear(String texto) {
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(texto));
    } catch (_) {
      return texto;
    }
  }
}
