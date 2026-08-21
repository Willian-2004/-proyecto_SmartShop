import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'config/api_config.dart';
import 'services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const GestorShopApp());
}

class GestorShopApp extends StatelessWidget {
  const GestorShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GestorShop Móvil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B5E20),
        useMaterial3: true,
      ),
      home: const PantallaConectividad(),
    );
  }
}

class PantallaConectividad extends StatefulWidget {
  const PantallaConectividad({super.key});

  @override
  State<PantallaConectividad> createState() => _PantallaConectividadState();
}

class _PantallaConectividadState extends State<PantallaConectividad> {
  final ApiService _api = ApiService();

  bool _cargando = false;
  ResultadoApi? _resultado;
  String _ultimaAccion = '';

  Future<void> _ejecutar(String etiqueta, Future<ResultadoApi> Function() accion) async {
    setState(() {
      _cargando = true;
      _ultimaAccion = etiqueta;
      _resultado = null;
    });

    final resultado = await accion();

    if (!mounted) return;

    setState(() {
      _cargando = false;
      _resultado = resultado;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GestorShop — Prueba de conectividad'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'URL base de la API (desde .env)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(ApiConfig.baseUrl),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _cargando ? null : () => _ejecutar('GET /ping', _api.ping),
                  child: const Text('Probar /ping'),
                ),
                FilledButton.tonal(
                  onPressed: _cargando ? null : () => _ejecutar('POST /login', _api.login),
                  child: const Text('Login JWT'),
                ),
                FilledButton.tonal(
                  onPressed: _cargando ? null : () => _ejecutar('GET /productos', _api.productos),
                  child: const Text('Listar productos'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_cargando) const LinearProgressIndicator(),
            if (_resultado != null) _tarjetaResultado(_resultado!),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _resultado?.detalle ?? _resultado?.cuerpo ?? 'Sin respuesta todavía.',
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaResultado(ResultadoApi r) {
    final color = r.ok ? Colors.green.shade100 : Colors.red.shade100;

    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _ultimaAccion,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('HTTP ${r.codigo == 0 ? '—' : r.codigo}   •   ${r.milisegundos} ms'),
          ],
        ),
      ),
    );
  }
}
