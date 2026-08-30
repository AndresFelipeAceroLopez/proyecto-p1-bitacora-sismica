/// Severidad calculada a partir de la magnitud del impacto.
/// Umbrales documentados y justificados en docs/decisiones.md.
enum Severidad { leve, moderado, fuerte }

Severidad severidadDesdeTexto(String texto) => switch (texto) {
      'moderado' => Severidad.moderado,
      'fuerte' => Severidad.fuerte,
      _ => Severidad.leve,
    };

extension SeveridadTexto on Severidad {
  String get texto => switch (this) {
        Severidad.leve => 'leve',
        Severidad.moderado => 'moderado',
        Severidad.fuerte => 'fuerte',
      };
}

class EventoImpacto {
  final String claveCliente; // UUID generado en el cliente: garantiza idempotencia
  final double magnitud;
  final Severidad severidad;
  final double? latitud;
  final double? longitud;
  final double? precisionM;
  final DateTime ocurridoEn;
  final bool sincronizado;

  const EventoImpacto({
    required this.claveCliente,
    required this.magnitud,
    required this.severidad,
    required this.ocurridoEn,
    this.latitud,
    this.longitud,
    this.precisionM,
    this.sincronizado = false,
  });

  EventoImpacto copiarCon({bool? sincronizado}) => EventoImpacto(
        claveCliente: claveCliente,
        magnitud: magnitud,
        severidad: severidad,
        latitud: latitud,
        longitud: longitud,
        precisionM: precisionM,
        ocurridoEn: ocurridoEn,
        sincronizado: sincronizado ?? this.sincronizado,
      );

  Map<String, dynamic> aMapaLocal() => {
        'clave_cliente': claveCliente,
        'magnitud': magnitud,
        'severidad': severidad.texto,
        'latitud': latitud,
        'longitud': longitud,
        'precision_m': precisionM,
        'ocurrido_en': ocurridoEn.toIso8601String(),
        'sincronizado': sincronizado ? 1 : 0,
      };

  factory EventoImpacto.desdeMapaLocal(Map<String, dynamic> mapa) => EventoImpacto(
        claveCliente: mapa['clave_cliente'] as String,
        magnitud: (mapa['magnitud'] as num).toDouble(),
        severidad: severidadDesdeTexto(mapa['severidad'] as String),
        latitud: (mapa['latitud'] as num?)?.toDouble(),
        longitud: (mapa['longitud'] as num?)?.toDouble(),
        precisionM: (mapa['precision_m'] as num?)?.toDouble(),
        ocurridoEn: DateTime.parse(mapa['ocurrido_en'] as String),
        sincronizado: (mapa['sincronizado'] as int) == 1,
      );

  Map<String, dynamic> aJsonApi(String dispositivoId) => {
        'dispositivoId': dispositivoId,
        'claveCliente': claveCliente,
        'magnitud': magnitud,
        'severidad': severidad.texto,
        'latitud': latitud,
        'longitud': longitud,
        'precisionM': precisionM,
        'ocurridoEn': ocurridoEn.toUtc().toIso8601String(),
      };
}
