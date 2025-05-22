
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('facplus.db');
    return _database!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  static Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS auth (
        id INTEGER PRIMARY KEY,
        email TEXT,
        password TEXT,
        token TEXT,
        token_timestamp TEXT,
        ruc TEXT,
        dias_expiracion INTEGER,
        fecha_expiracion TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS clientes (
        id INTEGER PRIMARY KEY,
        id_usuario INTEGER,
        id_tipo_documento INTEGER,
        documento TEXT,
        nombres TEXT,
        apellidos TEXT,
        razon_social TEXT,
        direccion TEXT,
        telefono TEXT,
        email TEXT,
        estado INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS productos (
        id INTEGER PRIMARY KEY,
        id_usuario INTEGER,
        id_tipo_producto INTEGER,
        descripcion TEXT,
        descripcion_producto TEXT,
        codigo TEXT,
        precio REAL,
        id_cantidad_iva INTEGER,
        total_iva REAL,
        aplica_ice INTEGER,
        id_codigo_ice TEXT,
        tarifa_ice TEXT,
        total_ice TEXT,
        irbpnr TEXT,
        precio_total REAL,
        estado INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS formas_pago (
        id INTEGER PRIMARY KEY,
        codigo TEXT,
        descripcion TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');
  }

  Future<void> saveRuc(String ruc) async {
    final db = await DatabaseHelper.database;

    final existing = await db.query('auth', limit: 1);
    if (existing.isEmpty) {
      await db.insert('auth', {'ruc': ruc});
    } else {
      await db.update('auth', {'ruc': ruc});
    }
  }

  Future<String?> getRuc() async {
    final db = await DatabaseHelper.database;

    final result = await db.query('auth', columns: ['ruc'], limit: 1);
    if (result.isNotEmpty && result.first['ruc'] != null) {
      return result.first['ruc'] as String;
    }
    return null;
  }


  Future<void> saveToken(String token) async {
    final db = await DatabaseHelper.database;

    final existing = await db.query('auth', limit: 1);
    if (existing.isEmpty) {
      await db.insert('auth', {'token': token});
    } else {
      await db.update('auth', {'token': token});
    }
  }

}