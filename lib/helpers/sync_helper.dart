import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:facturador_app/config.dart';
import '../helpers/DatabaseHelper.dart';

enum SyncType { full, partial }

class SyncHelper {
  static Future<void> synchronize(
    SyncType type,
    void Function(double progress) updateProgress,
  ) async {
    // Ajusta la cantidad de pasos si cambias la cantidad de llamadas
    final totalSteps = type == SyncType.full ? 10 : 6;
    int step = 0;

    void nextStep() {
      step++;
      updateProgress(step / totalSteps);
    }

    if (type == SyncType.full) {
      await obtenerClientes(); nextStep();
      await obtenerProductos(); nextStep();
      await obtenerEstablecimientos(); nextStep();
      await obtenerPuntosVenta(); nextStep();
      await obtenerFormasPago(); nextStep();
      await obtenerActividadesEconomicas(); nextStep();
      await obtenerProvincias(); nextStep();
      await obtenerCantones(); nextStep();
    } else {
      await obtenerClientes(); nextStep();
      await obtenerProductos(); nextStep();
      await obtenerEstablecimientos(); nextStep();
      await obtenerPuntosVenta(); nextStep();
    }
    await obtenerFacturas(); nextStep();
    await obtenerNotasCredito(); nextStep();
    await obtenerGuiasRemision(); nextStep();
  }

  static Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  static Future<void> obtenerClientes() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerClientes");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var cliente in data['message']) {
        await db.insert('clientes', cliente, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerProductos() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerProductos");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('productos', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerEstablecimientos() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerEstablecimientos");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('establecimientos', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerPuntosVenta() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerPuntosVenta");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('puntos_venta', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerFormasPago() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerFormasPago");
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['data']) {
        await db.insert('formas_pago', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerActividadesEconomicas() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerActividadesEconomicas");
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('actividades_economicas', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerProvincias() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerProvincias");
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('provincias', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerCantones() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerCantones");
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('cantones', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerFacturas() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/BuscarFacturas");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('facturas', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerNotasCredito() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/BuscarNotasCredito");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('notas_credito', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerGuiasRemision() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/BuscarGuiasRemision");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var item in data['message']) {
        await db.insert('guias_remision', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }
}