import '../entidades/evento_impacto.dart';

/// Umbrales de clasificacion, documentados con datos reales en
/// docs/decisiones.md.
Severidad calcularSeveridad(double magnitud) {
  if (magnitud < 20) return Severidad.leve;
  if (magnitud < 35) return Severidad.moderado;
  return Severidad.fuerte;
}
