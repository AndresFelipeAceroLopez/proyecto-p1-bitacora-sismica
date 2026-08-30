import 'package:bitacora_sismica/dominio/entidades/evento_impacto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el mapa local y el mapa de vuelta reconstruyen el mismo evento', () {
    final original = EventoImpacto(
      claveCliente: 'clave-123',
      magnitud: 22.5,
      severidad: Severidad.moderado,
      latitud: 4.65,
      longitud: -74.1,
      precisionM: 8.0,
      ocurridoEn: DateTime.utc(2026, 8, 30, 15, 0, 0),
      sincronizado: true,
    );

    final reconstruido = EventoImpacto.desdeMapaLocal(original.aMapaLocal());

    expect(reconstruido.claveCliente, original.claveCliente);
    expect(reconstruido.magnitud, original.magnitud);
    expect(reconstruido.severidad, original.severidad);
    expect(reconstruido.latitud, original.latitud);
    expect(reconstruido.ocurridoEn, original.ocurridoEn);
    expect(reconstruido.sincronizado, isTrue);
  });

  test('aJsonApi incluye el dispositivoId y usa camelCase segun el contrato', () {
    final evento = EventoImpacto(
      claveCliente: 'clave-abc',
      magnitud: 40.0,
      severidad: Severidad.fuerte,
      ocurridoEn: DateTime.utc(2026, 8, 30),
    );

    final json = evento.aJsonApi('dispositivo-xyz');

    expect(json['dispositivoId'], 'dispositivo-xyz');
    expect(json['claveCliente'], 'clave-abc');
    expect(json['severidad'], 'fuerte');
  });
}
