import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/permisos/permisos_app.dart';
import '../providers/providers.dart';
import '../widgets/tarjeta_evento.dart';

class PaginaBitacora extends ConsumerStatefulWidget {
  const PaginaBitacora({super.key});

  @override
  ConsumerState<PaginaBitacora> createState() => _PaginaBitacoraState();
}

class _PaginaBitacoraState extends ConsumerState<PaginaBitacora> {
  bool _vigilando = false;
  String? _mensajeError;

  Future<void> _alternarVigilancia() async {
    if (_vigilando) {
      await ref.read(vigiaImpactosProvider).detener();
      setState(() => _vigilando = false);
      return;
    }

    final estadoPermiso = await verificarPermisoUbicacion();
    if (estadoPermiso != EstadoPermisoUbicacion.concedido && mounted) {
      setState(() => _mensajeError = _mensajeParaPermiso(estadoPermiso));
      // La app sigue funcionando: el evento se registra igual sin GPS.
    } else if (mounted) {
      setState(() => _mensajeError = null);
    }

    ref.read(vigiaImpactosProvider).iniciar();
    setState(() => _vigilando = true);
  }

  String _mensajeParaPermiso(EstadoPermisoUbicacion estado) => switch (estado) {
        EstadoPermisoUbicacion.servicioDesactivado =>
          'El GPS esta desactivado. Los eventos se registraran sin coordenada.',
        EstadoPermisoUbicacion.denegado || EstadoPermisoUbicacion.denegadoPermanente =>
          'Permiso de ubicacion denegado. Los eventos se registraran sin coordenada.',
        EstadoPermisoUbicacion.concedido => '',
      };

  @override
  Widget build(BuildContext context) {
    final eventosAsync = ref.watch(eventosProvider);
    final estadoRed = ref.watch(estadoRedProvider);
    final ajustes = ref.watch(ajustesVigiaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitacora sismica CEET'),
        actions: [
          IconButton(
            icon: Icon(estadoRed.valueOrNull == EstadoRed.sinConexion
                ? Icons.cloud_off
                : Icons.cloud_queue),
            tooltip: 'Estado de conexion',
            onPressed: null,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_mensajeError != null)
            MaterialBanner(
              content: Text(_mensajeError!),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _mensajeError = null),
                  child: const Text('Entendido'),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Umbral: ${ajustes.umbral.toStringAsFixed(1)} m/s² · '
                    'Reposo: ${ajustes.reposo.inMilliseconds} ms',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _alternarVigilancia,
                  icon: Icon(_vigilando ? Icons.stop : Icons.play_arrow),
                  label: Text(_vigilando ? 'Detener' : 'Iniciar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: eventosAsync.when(
              data: (eventos) => eventos.isEmpty
                  ? const Center(child: Text('Sin eventos registrados todavia.'))
                  : ListView.builder(
                      itemCount: eventos.length,
                      itemBuilder: (context, i) => TarjetaEvento(evento: eventos[i]),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error leyendo la cola local: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
