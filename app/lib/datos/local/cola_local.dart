import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../dominio/entidades/evento_impacto.dart';

/// Cola sin conexion sobre SQLite. Todo evento se guarda aqui primero;
/// nunca se pierde aunque el envio a la API falle.
class ColaLocal {
  static const _nombreBd = 'bitacora_sismica.db';
  Database? _db;

  Future<Database> get _instancia async {
    if (_db != null) return _db!;
    final ruta = p.join(await getDatabasesPath(), _nombreBd);
    _db = await openDatabase(
      ruta,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE evento_impacto (
          clave_cliente TEXT PRIMARY KEY,
          magnitud REAL NOT NULL,
          severidad TEXT NOT NULL,
          latitud REAL,
          longitud REAL,
          precision_m REAL,
          ocurrido_en TEXT NOT NULL,
          sincronizado INTEGER NOT NULL DEFAULT 0
        )
      '''),
    );
    return _db!;
  }

  Future<void> encolar(EventoImpacto evento) async {
    final db = await _instancia;
    await db.insert(
      'evento_impacto',
      evento.aMapaLocal(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<EventoImpacto>> pendientes() async {
    final db = await _instancia;
    final filas = await db.query(
      'evento_impacto',
      where: 'sincronizado = 0',
      orderBy: 'ocurrido_en ASC',
    );
    return filas.map(EventoImpacto.desdeMapaLocal).toList();
  }

  Future<List<EventoImpacto>> todos() async {
    final db = await _instancia;
    final filas = await db.query('evento_impacto', orderBy: 'ocurrido_en DESC');
    return filas.map(EventoImpacto.desdeMapaLocal).toList();
  }

  Future<void> marcarSincronizado(String claveCliente) async {
    final db = await _instancia;
    await db.update(
      'evento_impacto',
      {'sincronizado': 1},
      where: 'clave_cliente = ?',
      whereArgs: [claveCliente],
    );
  }
}
