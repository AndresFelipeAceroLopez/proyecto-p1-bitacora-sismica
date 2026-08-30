import 'package:dio/dio.dart';

import '../../core/constantes/constantes_app.dart';
import '../../dominio/entidades/evento_impacto.dart';
import '../local/cola_local.dart';
import 'identidad_dispositivo.dart';

/// Cliente HTTP del contrato de la API descrito en docs/contrato-api.md.
class ApiEventos {
  final Dio _dio;
  final ColaLocal cola;
  final IdentidadDispositivo identidad;

  bool _sincronizando = false;

  ApiEventos({required this.cola, required this.identidad, Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: urlBaseApi,
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 8),
            ));

  Future<void> crear(EventoImpacto evento) async {
    final dispositivoId = await identidad.obtenerOCrear(_dio);
    await _dio.post('/api/eventos', data: evento.aJsonApi(dispositivoId));
  }

  /// Sube toda la cola pendiente en un solo envio (POST /api/eventos/lote).
  /// Es seguro llamarlo varias veces seguidas: se protege contra
  /// ejecuciones concurrentes con [_sincronizando].
  Future<void> sincronizarPendientes() async {
    if (_sincronizando) return;
    _sincronizando = true;
    try {
      final pendientes = await cola.pendientes();
      if (pendientes.isEmpty) return;

      final dispositivoId = await identidad.obtenerOCrear(_dio);
      final respuesta = await _dio.post('/api/eventos/lote', data: {
        'eventos': pendientes.map((e) => e.aJsonApi(dispositivoId)).toList(),
      });

      final resultado = (respuesta.data['resultado'] as List).cast<Map>();
      for (final item in resultado) {
        if (item['estado'] == 'creado' || item['estado'] == 'ya_existia') {
          await cola.marcarSincronizado(item['claveCliente'] as String);
        }
      }
    } on DioException {
      // Sin red o servidor caido: la cola queda intacta para el proximo intento.
    } finally {
      _sincronizando = false;
    }
  }

  Future<Map<String, dynamic>> listarHistorico({
    DateTime? desde,
    DateTime? hasta,
    String? severidad,
  }) async {
    final respuesta = await _dio.get('/api/eventos', queryParameters: {
      if (desde != null) 'desde': desde.toUtc().toIso8601String(),
      if (hasta != null) 'hasta': hasta.toUtc().toIso8601String(),
      if (severidad != null) 'severidad': severidad,
    });
    return respuesta.data as Map<String, dynamic>;
  }
}
