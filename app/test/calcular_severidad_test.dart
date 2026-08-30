import 'package:bitacora_sismica/dominio/casos_uso/calcular_severidad.dart';
import 'package:bitacora_sismica/dominio/entidades/evento_impacto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calcularSeveridad', () {
    test('magnitudes por debajo de 20 son leves', () {
      expect(calcularSeveridad(15.0), Severidad.leve);
      expect(calcularSeveridad(19.9), Severidad.leve);
    });

    test('magnitudes entre 20 (incluido) y 35 son moderadas', () {
      expect(calcularSeveridad(20.0), Severidad.moderado);
      expect(calcularSeveridad(34.9), Severidad.moderado);
    });

    test('magnitudes de 35 en adelante son fuertes', () {
      expect(calcularSeveridad(35.0), Severidad.fuerte);
      expect(calcularSeveridad(120.0), Severidad.fuerte);
    });
  });
}
