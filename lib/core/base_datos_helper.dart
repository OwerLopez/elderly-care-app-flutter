import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../data/models/reminder.dart';
import '../data/models/signo_vital.dart';
import '../data/models/contacto.dart';
import '../data/models/ficha_medica.dart';

class BaseDatosHelper {
  static final BaseDatosHelper instance = BaseDatosHelper._init();
  static Database? _database;

  BaseDatosHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cuidado_mayor_v5.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSignosVitalesTable(db);
    }
    if (oldVersion < 3) {
      await _createFichaMedicaTable(db);
    }
    if (oldVersion < 4) {
      // Migración v4: Integración de campos para la gestión de inventario de medicamentos.
      await db.execute('ALTER TABLE recordatorios ADD COLUMN stockActual INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE recordatorios ADD COLUMN dosis INTEGER DEFAULT 1');
      await db.execute('ALTER TABLE recordatorios ADD COLUMN avisarBajoStock INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE recordatorios ADD COLUMN umbralAviso INTEGER DEFAULT 5');
    }
    if (oldVersion < 5) {
      // Migración v5: Soporte para recordatorios recurrentes.
      await db.execute('ALTER TABLE recordatorios ADD COLUMN esRecurrente INTEGER DEFAULT 0');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recordatorios (
        id TEXT PRIMARY KEY,
        titulo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        instruccion TEXT,
        hora_h INTEGER NOT NULL,
        hora_m INTEGER NOT NULL,
        tipo INTEGER NOT NULL,
        estado INTEGER NOT NULL,
        fecha TEXT NOT NULL,
        stockActual INTEGER DEFAULT 0,
        dosis INTEGER DEFAULT 1,
        avisarBajoStock INTEGER DEFAULT 0,
        umbralAviso INTEGER DEFAULT 5,
        esRecurrente INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE contactos (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        relacion TEXT NOT NULL,
        telefono TEXT NOT NULL,
        correo TEXT,
        imagen_url TEXT
      )
    ''');

    await _createSignosVitalesTable(db);
    await _createFichaMedicaTable(db);
  }

  Future _createSignosVitalesTable(Database db) async {
    await db.execute('''
      CREATE TABLE signos_vitales (
        id TEXT PRIMARY KEY,
        tipo TEXT NOT NULL,
        valor TEXT NOT NULL,
        unidad TEXT NOT NULL,
        fecha TEXT NOT NULL
      )
    ''');
  }

  Future _createFichaMedicaTable(Database db) async {
    await db.execute('''
      CREATE TABLE ficha_medica (
        id TEXT PRIMARY KEY,
        tipoSangre TEXT,
        alergias TEXT,
        condiciones TEXT,
        peso TEXT,
        altura TEXT,
        numeroSeguro TEXT,
        nombreSeguro TEXT,
        notasDoctor TEXT
      )
    ''');
  }

  // Ficha Medica
  Future<void> insertarFichaMedica(FichaMedica f) async {
    final db = await instance.database;
    await db.insert('ficha_medica', f.aMapa(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<FichaMedica?> obtenerFichaMedica() async {
    final db = await instance.database;
    final res = await db.query('ficha_medica', where: 'id = ?', whereArgs: ['principal']);
    if (res.isNotEmpty) {
      return FichaMedica.desdeMapa(res.first);
    }
    return null;
  }

  // Operaciones de Recordatorios
  Future<void> insertarRecordatorio(Recordatorio r) async {
    final db = await instance.database;
    await db.insert('recordatorios', r.aMapa(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Recordatorio>> obtenerRecordatorios() async {
    final db = await instance.database;
    final resultado = await db.query('recordatorios');
    return resultado.map((json) => Recordatorio.desdeMapa(json)).toList();
  }

  Future<Recordatorio?> obtenerRecordatorioPorId(String id) async {
    final db = await instance.database;
    final res = await db.query('recordatorios', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) {
      return Recordatorio.desdeMapa(res.first);
    }
    return null;
  }

  // Operaciones de Signos Vitales
  Future<void> insertarSignoVital(SignoVital s) async {
    final db = await instance.database;
    await db.insert('signos_vitales', s.aMapa(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SignoVital>> obtenerSignosVitales() async {
    final db = await instance.database;
    final resultado = await db.query('signos_vitales', orderBy: 'fecha DESC');
    return resultado.map((json) => SignoVital.desdeMapa(json)).toList();
  }

  Future<void> actualizarEstado(String id, EstadoRecordatorio estado) async {
    final db = await instance.database;
    await db.update(
      'recordatorios',
      {'estado': estado.index},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> eliminarRecordatorio(String id) async {
    final db = await instance.database;
    await db.delete('recordatorios', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertarContacto(Contacto c) async {
    final db = await instance.database;
    await db.insert('contactos', c.aMapa(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> eliminarContacto(String id) async {
    final db = await instance.database;
    await db.delete('contactos', where: 'id = ?', whereArgs: [id]);
  }
}
