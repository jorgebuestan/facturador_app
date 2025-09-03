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

    final db = await openDatabase(
      path,
      version: 4, // súbelo para forzar migración si ya hay installs
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );

    // 🔒 Red de seguridad: asegura que la tabla tenga is_api
    await _ensureFacturasHasIsApi(db);

    return db;
  }

  static Future _ensureFacturasHasIsApi(Database db) async {
    final res = await db.rawQuery('PRAGMA table_info(facturas)');
    final hasIsApi = res.any((row) =>
        (row['name'] as String).toLowerCase() == 'is_api');
    if (!hasIsApi) {
      await db.execute(
        "ALTER TABLE facturas ADD COLUMN is_api INTEGER NOT NULL DEFAULT 0"
      );
    }
  }

  // Se ejecuta solo una vez cuando la base es creada por primera vez
  static Future _createDB(Database db, int version) async {
    await _createTables(db);
  }

  // Se ejecuta cuando cambias el número de versión de la base de datos
  static Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {

      await db.execute('''
        CREATE TABLE IF NOT EXISTS auth (
          id INTEGER PRIMARY KEY,
          email TEXT,
          password TEXT,
          ruc TEXT,
          tipo_plan TEXT,
          fecha_expiracion_plan TEXT,
          fecha_emision_firma TEXT,
          fecha_expiracion_firma TEXT,
          dias_expiracion INTEGER,
          transacciones_disponibles INTEGER,
          transacciones_totales INTEGER,
          transacciones_consumidas INTEGER,
          autoridad_certificacion TEXT,
          token TEXT,
          token_timestamp TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user (
          id INTEGER PRIMARY KEY,
          ruc TEXT,
          apellidos TEXT,
          nombres TEXT,
          razon_social TEXT,
          obligado_contabilidad BOOLEAN,
          id_tipo_contribuyente INTEGER,
          id_tipo_regimen INTEGER,
          direccion TEXT,
          direccion_sucursal TEXT,
          telefono TEXT,
          email TEXT,
          clave_firma TEXT,
          contribuyente_especial BOOLEAN,
          email_comprobante_electronico TEXT,
          id_tipo_ambiente INTEGER,
          imprimir_ticket BOOLEAN,
          autorizar_comprobantes_automaticamente BOOLEAN,
          logo TEXT,
          extension_logo TEXT,
          estado INTEGER,
          created_at TEXT,
          updated_at TEXT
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
          estado BOOLEAN,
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
          estado BOOLEAN,
          created_at TEXT,
          updated_at TEXT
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
      await _initCantidadIva(db);

      await db.execute('''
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
          estado BOOLEAN,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      /*await db.execute('''
        CREATE TABLE IF NOT EXISTS actividades_economicas (
          id INTEGER PRIMARY KEY,
          codigo TEXT,
          descripcion TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');*/

      await db.execute('''
        CREATE TABLE IF NOT EXISTS provincias (
          id INTEGER PRIMARY KEY,
          nombre TEXT,
          estado TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS cantones (
          id INTEGER PRIMARY KEY,
          id_provincia INTEGER,
          nombre TEXT,
          estado TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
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
          extension_logo TEXT,
          estado BOOLEAN,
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

      await db.execute('''
        CREATE TABLE IF NOT EXISTS facturas (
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
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_factura TEXT,
          observaciones TEXT,
          is_api INTEGER NOT NULL DEFAULT 0,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS facturas_detalle (
          id INTEGER PRIMARY KEY,
          id_factura INTEGER,
          id_producto INTEGER,
          descripcion_producto TEXT,
          id_cantidad_iva INTEGER,
          codigo_ice TEXT,
          cantidad_producto REAL,
          precio_individual REAL,
          valor_iva REAL,
          descuento REAL,
          subtotal REAL,
          valor_ice REAL,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notas_credito (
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
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_nota_credito TEXT,
          motivo TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notas_credito_detalle (
          id INTEGER PRIMARY KEY,
          id_nota_credito INTEGER,
          id_producto INTEGER,
          id_cantidad_iva INTEGER,
          codigo_ice TEXT,
          cantidad_producto REAL,
          precio_individual REAL,
          valor_iva REAL,
          descuento REAL,
          subtotal REAL,
          valor_ice REAL,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS guias_remision (
          id INTEGER PRIMARY KEY,
          id_usuario INTEGER,
          id_tipo_comprobante TEXT,
          id_factura INTEGER,
          numero_establecimiento TEXT,
          numero_punto_venta TEXT,
          secuencia TEXT,
          id_cliente INTEGER,
          ruc_transportista TEXT,
          nombre_transportista TEXT,
          placa_vehiculo TEXT,
          fecha_partida_transporte TEXT,
          fecha_llegada_transporte TEXT,
          motivo TEXT,
          direccion_partida TEXT,
          destino TEXT,
          ruta TEXT,
          documento_aduanero TEXT,
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_guia_remision TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS guias_remision_detalle (
          id INTEGER PRIMARY KEY,
          id_guia_remision INTEGER,
          id_producto INTEGER,
          id_cantidad_iva INTEGER,
          created_at TEXT,
          updated_at TEXT
        )
      ''');
    }

    if (oldVersion < 3) {
      final res = await db.rawQuery('PRAGMA table_info(facturas)');
      final hasIsApi = res.any((row) =>
          (row['name'] as String).toLowerCase() == 'is_api');
      if (!hasIsApi) {
        await db.execute(
          "ALTER TABLE facturas ADD COLUMN is_api INTEGER NOT NULL DEFAULT 0"
        );
      }
    }
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
        CREATE TABLE IF NOT EXISTS auth (
          id INTEGER PRIMARY KEY,
          email TEXT,
          password TEXT,
          ruc TEXT,
          tipo_plan TEXT,
          fecha_expiracion_plan TEXT,
          fecha_emision_firma TEXT,
          fecha_expiracion_firma TEXT,
          dias_expiracion INTEGER,
          transacciones_disponibles INTEGER,
          transacciones_totales INTEGER,
          transacciones_consumidas INTEGER,
          autoridad_certificacion TEXT,
          token TEXT,
          token_timestamp TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user (
          id INTEGER PRIMARY KEY,
          ruc TEXT,
          apellidos TEXT,
          nombres TEXT,
          razon_social TEXT,
          obligado_contabilidad BOOLEAN,
          id_tipo_contribuyente INTEGER,
          id_tipo_regimen INTEGER,
          direccion TEXT,
          direccion_sucursal TEXT,
          telefono TEXT,
          email TEXT,
          clave_firma TEXT,
          contribuyente_especial BOOLEAN,
          email_comprobante_electronico TEXT,
          id_tipo_ambiente INTEGER,
          imprimir_ticket BOOLEAN,
          autorizar_comprobantes_automaticamente BOOLEAN,
          logo TEXT,
          extension_logo TEXT,
          estado INTEGER,
          created_at TEXT,
          updated_at TEXT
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
        estado BOOLEAN,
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
        estado BOOLEAN,
        created_at TEXT,
        updated_at TEXT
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
      await _initCantidadIva(db);

    await db.execute('''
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
          estado BOOLEAN,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      /*await db.execute('''
        CREATE TABLE IF NOT EXISTS actividades_economicas (
          id INTEGER PRIMARY KEY,
          codigo TEXT,
          descripcion TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');*/

      await db.execute('''
        CREATE TABLE IF NOT EXISTS provincias (
          id INTEGER PRIMARY KEY,
          nombre TEXT,
          estado TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS cantones (
          id INTEGER PRIMARY KEY,
          id_provincia INTEGER,
          nombre TEXT,
          estado TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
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
          extension_logo TEXT,
          estado BOOLEAN,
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

      await db.execute('''
        CREATE TABLE IF NOT EXISTS facturas (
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
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_factura TEXT,
          observaciones TEXT,
          is_api INTEGER NOT NULL DEFAULT 0,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS facturas_detalle (
          id INTEGER PRIMARY KEY,
          id_factura INTEGER,
          id_producto INTEGER,
          descripcion_producto TEXT,
          id_cantidad_iva INTEGER,
          codigo_ice TEXT,
          cantidad_producto REAL,
          precio_individual REAL,
          valor_iva REAL,
          descuento REAL,
          subtotal REAL,
          valor_ice REAL,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notas_credito (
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
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_nota_credito TEXT,
          motivo TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notas_credito_detalle (
          id INTEGER PRIMARY KEY,
          id_nota_credito INTEGER,
          id_producto INTEGER,
          id_cantidad_iva INTEGER,
          codigo_ice TEXT,
          cantidad_producto REAL,
          precio_individual REAL,
          valor_iva REAL,
          descuento REAL,
          subtotal REAL,
          valor_ice REAL,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS guias_remision (
          id INTEGER PRIMARY KEY,
          id_usuario INTEGER,
          id_tipo_comprobante TEXT,
          id_factura INTEGER,
          numero_establecimiento TEXT,
          numero_punto_venta TEXT,
          secuencia TEXT,
          id_cliente INTEGER,
          ruc_transportista TEXT,
          nombre_transportista TEXT,
          placa_vehiculo TEXT,
          fecha_partida_transporte TEXT,
          fecha_llegada_transporte TEXT,
          motivo TEXT,
          direccion_partida TEXT,
          destino TEXT,
          ruta TEXT,
          documento_aduanero TEXT,
          firmado BOOLEAN,
          respuesta_sri TEXT,
          id_estado_documento INTEGER,
          autorizacion TEXT,
          fecha_guia_remision TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS guias_remision_detalle (
          id INTEGER PRIMARY KEY,
          id_guia_remision INTEGER,
          id_producto INTEGER,
          id_cantidad_iva INTEGER,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

    // Puedes llamar aquí directamente otras tablas si quieres que existan desde el inicio
  }

  // Métodos auxiliares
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

  // Elimina y recrea la base (solo en desarrollo)  
  static Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'facplus.db');
    await deleteDatabase(path);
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

  static Future<int?> obtenerIdUsuarioActual() async {
    final db = await database;
    final result = await db.query('user', limit: 1);
    if (result.isNotEmpty) {
      return result.first['id'] as int?;
    }
    return null;
  }
  
}


