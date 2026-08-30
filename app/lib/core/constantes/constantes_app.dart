/// URL base de la API. En un emulador Android, 10.0.2.2 apunta al localhost
/// de la maquina anfitriona. Para dispositivo fisico, usar la IP de la
/// maquina en la red local (ver docs/decisiones.md).
const String urlBaseApi = String.fromEnvironment(
  'URL_BASE_API',
  defaultValue: 'http://10.0.2.2:3000',
);

/// Umbral de magnitud (m/s^2, sin gravedad) que dispara un evento.
/// Justificado con pruebas reales en docs/decisiones.md.
const double umbralImpactoPorDefecto = 15.0;

/// Tiempo minimo entre dos impactos consecutivos, para no duplicar
/// el mismo golpe como varios eventos.
const Duration reposoImpactoPorDefecto = Duration(milliseconds: 900);
