import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constantes/constantes_app.dart';
import '../../datos/local/cola_local.dart';
import '../../datos/red/api_eventos.dart';
import '../../datos/red/identidad_dispositivo.dart';
import '../../datos/servicios/vigia_impactos.dart';
import '../../dominio/entidades/evento_impacto.dart';

/// autoDispose: si el usuario sale de la pantalla, la cola se libera junto
/// con todo lo que dependa de ella. No es un recurso que valga la pena
/// mantener vivo en toda la app.
final colaLocalProvider = Provider.autoDispose<ColaLocal>((ref) => ColaLocal());

final identidadDispositivoProvider =
    Provider.autoDispose<IdentidadDispositivo>((ref) => IdentidadDispositivo());

final apiEventosProvider = Provider.autoDispose<ApiEventos>((ref) {
  return ApiEventos(
    cola: ref.watch(colaLocalProvider),
    identidad: ref.watch(identidadDispositivoProvider),
  );
});

/// Ajustes configurables desde la app (RF-01). Los valores por defecto
/// estan documentados en docs/decisiones.md.
class AjustesVigia {
  final double umbral;
  final Duration reposo;
  const AjustesVigia({this.umbral = umbralImpactoPorDefecto, this.reposo = reposoImpactoPorDefecto});

  AjustesVigia copiarCon({double? umbral, Duration? reposo}) =>
      AjustesVigia(umbral: umbral ?? this.umbral, reposo: reposo ?? this.reposo);
}

class AjustesVigiaNotifier extends Notifier<AjustesVigia> {
  @override
  AjustesVigia build() => const AjustesVigia();

  void actualizarUmbral(double valor) => state = state.copiarCon(umbral: valor);
  void actualizarReposoMs(int ms) => state = state.copiarCon(reposo: Duration(milliseconds: ms));
}

final ajustesVigiaProvider = NotifierProvider<AjustesVigiaNotifier, AjustesVigia>(
  AjustesVigiaNotifier.new,
);

/// El provider crea el VigiaImpactos con los ajustes actuales y se encarga
/// de detener la suscripcion al acelerometro cuando el provider se destruye
/// (autoDispose): asi se cumple el criterio bloqueante de no dejar
/// suscripciones abiertas al salir de la pantalla.
final vigiaImpactosProvider = Provider.autoDispose<VigiaImpactos>((ref) {
  final ajustes = ref.watch(ajustesVigiaProvider);
  final vigia = VigiaImpactos(
    ref.watch(colaLocalProvider),
    ref.watch(apiEventosProvider),
    umbral: ajustes.umbral,
    reposo: ajustes.reposo,
  );
  ref.onDispose(vigia.dispose);
  return vigia;
});

enum EstadoRed { desconocido, conectado, sinConexion }

/// Dispara la sincronizacion automaticamente al recuperar conexion (RF-05).
final estadoRedProvider = StreamProvider.autoDispose<EstadoRed>((ref) async* {
  final api = ref.watch(apiEventosProvider);
  await for (final resultados in Connectivity().onConnectivityChanged) {
    final hayRed = resultados.any((r) => r != ConnectivityResult.none);
    if (hayRed) {
      unawaited(api.sincronizarPendientes());
      yield EstadoRed.conectado;
    } else {
      yield EstadoRed.sinConexion;
    }
  }
});

/// Lista reactiva de eventos: combina lo que ya hay en SQLite con los
/// nuevos eventos que va emitiendo VigiaImpactos mientras esta activo.
final eventosProvider =
    StreamProvider.autoDispose<List<EventoImpacto>>((ref) async* {
  final cola = ref.watch(colaLocalProvider);
  final vigia = ref.watch(vigiaImpactosProvider);

  var actuales = await cola.todos();
  yield actuales;

  await for (final _ in vigia.eventos) {
    actuales = await cola.todos();
    yield actuales;
  }
});
