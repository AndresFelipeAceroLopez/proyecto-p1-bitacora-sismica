import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Registra el equipo una sola vez (POST /api/dispositivos) y cachea el
/// UUID devuelto por el servidor en preferencias locales.
class IdentidadDispositivo {
  static const _clavePrefs = 'dispositivo_id';
  String? _memoria;

  Future<String> obtenerOCrear(Dio dio) async {
    if (_memoria != null) return _memoria!;

    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_clavePrefs);
    if (guardado != null) {
      _memoria = guardado;
      return guardado;
    }

    final identificador = '${Platform.operatingSystem}-${DateTime.now().microsecondsSinceEpoch}';
    final respuesta = await dio.post('/api/dispositivos', data: {
      'identificador': identificador,
      'modelo': Platform.operatingSystemVersion,
    });

    final id = respuesta.data['id'] as String;
    await prefs.setString(_clavePrefs, id);
    _memoria = id;
    return id;
  }
}
