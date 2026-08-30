import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:uuid/uuid.dart';

import '../../dominio/casos_uso/calcular_severidad.dart';
import '../../dominio/entidades/evento_impacto.dart';
import '../local/cola_local.dart';
import '../red/api_eventos.dart';

/// Escucha el acelerometro (sin gravedad), detecta impactos por encima de
/// [umbral] y los registra localmente antes de intentar subirlos.
///
/// Los valores por defecto de umbral y reposo estan documentados y
/// justificados con pruebas reales en docs/decisiones.md.
class VigiaImpactos {
  final ColaLocal cola;
  final ApiEventos api;
  final double umbral;
  final Duration reposo;

  DateTime _ultimo = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<UserAccelerometerEvent>? _sub;
  final _controladorEventos = StreamController<EventoImpacto>.broadcast();

  /// Emite cada evento apenas se registra localmente, para que la UI
  /// pueda refrescar la lista sin tener que releer SQLite por polling.
  Stream<EventoImpacto> get eventos => _controladorEventos.stream;

  VigiaImpactos(
    this.cola,
    this.api, {
    this.umbral = 15.0,
    this.reposo = const Duration(milliseconds: 900),
  });

  bool get activo => _sub != null;

  void iniciar() {
    if (_sub != null) return; // ya esta escuchando
    _sub = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    )
        .map((e) => sqrt(e.x * e.x + e.y * e.y + e.z * e.z))
        .where(_esImpactoNuevo)
        .listen(_registrar);
  }

  bool _esImpactoNuevo(double magnitud) {
    if (magnitud < umbral) return false;
    final ahora = DateTime.now();
    if (ahora.difference(_ultimo) < reposo) return false;
    _ultimo = ahora;
    return true;
  }

  Future<void> _registrar(double magnitud) async {
    final severidad = calcularSeveridad(magnitud);

    // Retroalimentacion haptica diferenciada por severidad (RF-03).
    unawaited(severidad == Severidad.fuerte
        ? HapticFeedback.heavyImpact()
        : HapticFeedback.lightImpact());

    Position? posicion;
    try {
      posicion = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 4));
    } catch (_) {
      posicion = null; // el evento vale aunque no haya GPS (RF-02, degradacion elegante)
    }

    final evento = EventoImpacto(
      claveCliente: const Uuid().v4(),
      magnitud: magnitud,
      severidad: severidad,
      latitud: posicion?.latitude,
      longitud: posicion?.longitude,
      precisionM: posicion?.accuracy,
      ocurridoEn: DateTime.now().toUtc(),
    );

    await cola.encolar(evento); // primero local: nunca se pierde (RF-04)
    _controladorEventos.add(evento);
    unawaited(api.sincronizarPendientes()); // RF-05: intenta subir, no bloquea
  }

  Future<void> detener() async {
    await _sub?.cancel();
    _sub = null;
  }

  void dispose() {
    _sub?.cancel();
    _controladorEventos.close();
  }
}
