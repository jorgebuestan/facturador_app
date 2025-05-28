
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
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  static Future _createDB(Database db, int version) async {
    await _createTables(db);
    await _initCantidadIva(db);
  }

  static Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute("""
        CREATE TABLE IF NOT EXISTS cantidad_iva (
        id INTEGER PRIMARY KEY,
        codigo TEXT,
        descripcion TEXT,
        valor REAL,
        created_at TEXT,
        updated_at TEXT
      )
      """);
      await _initCantidadIva(db);
    }
  }

  static Future<void> _createTables(Database db) async {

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

    await db.execute("""
      CREATE TABLE IF NOT EXISTS cantidad_iva (
        id INTEGER PRIMARY KEY,
        codigo TEXT,
        descripcion TEXT,
        valor REAL,
        created_at TEXT,
        updated_at TEXT
      )
    """);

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

    await db.execute("""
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
        id_codigo_ice INTEGER,
        tarifa_ice REAL,
        total_ice REAL,
        irbpnr REAL,
        precio_total REAL,
        estado INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    """);

    await db.execute("""
    CREATE TABLE IF NOT EXISTS establecimientos (
      id INTEGER PRIMARY KEY,
      id_usuario INTEGER,
      numero_establecimiento INTEGER,
      nombre_comercial TEXT,
      id_actividad_economica INTEGER,
      id_provincia INTEGER,
      id_canton INTEGER,
      direccion TEXT,
      telefono1 TEXT,
      telefono2 TEXT,
      email TEXT,
      estado INTEGER,
      created_at TEXT,
      updated_at TEXT
    )
  """);
  
    await db.execute("""
      CREATE TABLE IF NOT EXISTS puntos_venta (
        id INTEGER PRIMARY KEY,
        id_usuario INTEGER,
        id_tipo_comprobante INTEGER,
        numero_establecimiento INTEGER,
        numero_punto_venta INTEGER,
        secuencia INTEGER,
        nombre_comercial TEXT,
        direccion TEXT,
        logo TEXT,
        estado INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    """);

    await db.execute("""
      CREATE TABLE IF NOT EXISTS forma_pago (
        id INTEGER PRIMARY KEY,
        codigo TEXT,
        descripcion TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    """);

   await db.execute("""
    CREATE TABLE IF NOT EXISTS actividades_economicas (
      id INTEGER PRIMARY KEY,
      codigo TEXT,
      descripcion TEXT,
      created_at TEXT,
      updated_at TEXT
    )
  """);

   await db.execute("""
    CREATE TABLE IF NOT EXISTS provincias (
      id INTEGER PRIMARY KEY,
      nombre TEXT,
      estado TEXT,
      created_at TEXT,
      updated_at TEXT
    )
  """);

   await db.execute("""
      CREATE TABLE IF NOT EXISTS cantones (
        id INTEGER PRIMARY KEY,
        id_provincia INTEGER,
        nombre TEXT,
        estado TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    """);

   await db.execute("""
    CREATE TABLE IF NOT EXISTS factura (
      id INTEGER PRIMARY KEY,
      id_usuario INTEGER,
      id_tipo_comprobante TEXT,
      numero_establecimiento TEXT,
      numero_punto_venta TEXT,
      secuencia TEXT,
      id_cliente INTEGER,
      id_tipo_venta INTEGER,
      id_forma_pago INTEGER,
      subtotal REAL,
      descuento REAL,
      total_iva REAL,
      total_ice REAL,
      total_cobrar REAL,
      firmado INTEGER,
      respuesta_sri TEXT,
      id_estado_documento INTEGER,
      autorizacion TEXT,
      fecha_factura TEXT,
      observaciones TEXT,
      created_at TEXT,
      updated_at TEXT
    )
  """);

   await db.execute("""
    CREATE TABLE IF NOT EXISTS nota_credito (
      id INTEGER PRIMARY KEY,
      id_usuario INTEGER,
      id_tipo_comprobante TEXT,
      id_factura INTEGER,
      numero_establecimiento TEXT,
      numero_punto_venta TEXT,
      secuencia TEXT,
      id_cliente INTEGER,
      id_tipo_venta INTEGER,
      id_forma_pago INTEGER,
      subtotal REAL,
      descuento REAL,
      total_iva REAL,
      total_ice REAL,
      total_cobrar REAL,
      firmado INTEGER,
      respuesta_sri TEXT,
      id_estado_documento INTEGER,
      autorizacion TEXT,
      fecha_nota_credito TEXT,
      motivo TEXT,
      created_at TEXT,
      updated_at TEXT
    )
  """);

    await db.execute("""
      CREATE TABLE IF NOT EXISTS guia_remision (
        id INTEGER PRIMARY KEY,
        cliente_id INTEGER,
        motivo TEXT
      )
    """);

    await _initCantidadIva(db);
  }

  static Future<void> _initCantidadIva(Database db) async {
    final existing = await db.query('cantidad_iva');
    if (existing.isEmpty) { 
      await db.insert('cantidad_iva', {'id': 1, 'codigo': '0', 'descripcion': '0%', 'valor': 0.00});
      await db.insert('cantidad_iva', {'id': 2, 'codigo': '2', 'descripcion': '12%', 'valor': 0.12});
      await db.insert('cantidad_iva', {'id': 3, 'codigo': '3', 'descripcion': '14%', 'valor': 0.14});
      await db.insert('cantidad_iva', {'id': 4, 'codigo': '4', 'descripcion': '15%', 'valor': 0.15});
      await db.insert('cantidad_iva', {'id': 5, 'codigo': '5', 'descripcion': '5%', 'valor': 0.05});
      await db.insert('cantidad_iva', {'id': 6, 'codigo': '6', 'descripcion': 'NO OBJETO DE IMPUESTO', 'valor': 0.00});
      await db.insert('cantidad_iva', {'id': 7, 'codigo': '7', 'descripcion': 'EXENTO DE IVA', 'valor': 0.00});
      await db.insert('cantidad_iva', {'id': 8, 'codigo': '8', 'descripcion': 'IVA DIFERENCIADO (8%)', 'valor': 0.08});
      await db.insert('cantidad_iva', {'id': 9, 'codigo': '10', 'descripcion': '13%', 'valor': 0.13}); 
    }
  }

  static Future<void> resetDatabase() async {
    final db = await database;
    await db.execute('DROP TABLE IF EXISTS auth');
    await db.execute('DROP TABLE IF EXISTS clientes');
    await db.execute('DROP TABLE IF EXISTS productos');
    await db.execute('DROP TABLE IF EXISTS establecimientos');
    await db.execute('DROP TABLE IF EXISTS puntos_venta');
    await db.execute('DROP TABLE IF EXISTS forma_pago');
    await db.execute('DROP TABLE IF EXISTS actividades_economicas');
    await db.execute('DROP TABLE IF EXISTS provincias');
    await db.execute('DROP TABLE IF EXISTS cantones');
    await db.execute('DROP TABLE IF EXISTS factura');
    await db.execute('DROP TABLE IF EXISTS nota_credito');
    await db.execute('DROP TABLE IF EXISTS guia_remision');
    await db.execute('DROP TABLE IF EXISTS cantidad_iva');
    await _createTables(db);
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
