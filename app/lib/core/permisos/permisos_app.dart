import 'package:geolocator/geolocator.dart';

/// Resultado explicito de la verificacion de permisos, para que la UI
/// pueda mostrar un mensaje claro en vez de fallar en silencio
/// (regla de la degradacion del banco de proyectos).
enum EstadoPermisoUbicacion { concedido, denegado, denegadoPermanente, servicioDesactivado }

Future<EstadoPermisoUbicacion> verificarPermisoUbicacion() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    return EstadoPermisoUbicacion.servicioDesactivado;
  }

  var permiso = await Geolocator.checkPermission();
  if (permiso == LocationPermission.denied) {
    permiso = await Geolocator.requestPermission();
  }

  if (permiso == LocationPermission.deniedForever) {
    return EstadoPermisoUbicacion.denegadoPermanente;
  }
  if (permiso == LocationPermission.denied) {
    return EstadoPermisoUbicacion.denegado;
  }
  return EstadoPermisoUbicacion.concedido;
}
