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
      await obtenerPerfil(); nextStep();
      await obtenerClientes(); nextStep();
      await obtenerProductos(); nextStep();
      await obtenerEstablecimientos(); nextStep();
      await obtenerPuntosVenta(); nextStep();
      await obtenerFormasPago(); nextStep();
      //|await obtenerActividadesEconomicas(); nextStep();
      await obtenerProvincias(); nextStep();
      await obtenerCantones(); nextStep();
    } else {
      await obtenerPerfil(); nextStep();
      await obtenerClientes(); nextStep();
      await obtenerProductos(); nextStep();
      await obtenerEstablecimientos(); nextStep();
      await obtenerPuntosVenta(); nextStep();
    } 
    await obtenerFormasPago(); nextStep();
    await obtenerFacturas(); nextStep();
    await obtenerNotasCredito(); nextStep();
    await obtenerGuiasRemision(); nextStep();
  }

  static Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  static Future<void> obtenerPerfil() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerPerfil");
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
      final msg = data['message'];
      // Armamos el mapa con solo los campos de la tabla
      final userMap = {
        "id": msg["id"],
        "ruc": msg["ruc"],
        "apellidos": msg["apellidos"],
        "nombres": msg["nombres"],
        "razon_social": msg["razon_social"],
        "obligado_contabilidad": msg["obligado_contabilidad"],
        "id_tipo_contribuyente": msg["id_tipo_contribuyente"],
        "id_tipo_regimen": msg["id_tipo_regimen"],
        "direccion": msg["direccion"],
        "direccion_sucursal": msg["direccion_sucursal"],
        "telefono": msg["telefono"],
        "email": msg["email"],
        "clave_firma": msg["clave_firma"],
        "contribuyente_especial": msg["contribuyente_especial"],
        "email_comprobante_electronico": msg["email_comprobante_electronico"],
        "id_tipo_ambiente": msg["id_tipo_ambiente"],
        "imprimir_ticket": msg["imprimir_ticket"],
        "autorizar_comprobantes_automaticamente": msg["autorizar_comprobantes_automaticamente"],
        "logo": data["logo"], // Usar el base64 del root, NO el de msg["logo"]
        "extension_logo": data["extension_logo"],
        "estado": msg["estado"],
        "created_at": msg["created_at"],
        "updated_at": msg["updated_at"],
      };
      await db.insert('user', userMap, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  static Future<void> obtenerClientes() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerClientes");
    final idUsuario = await DatabaseHelper.obtenerIdUsuarioActual();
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
      await db.delete('clientes', where: 'id_usuario = ?', whereArgs: [idUsuario]);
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
    final idUsuario = await DatabaseHelper.obtenerIdUsuarioActual();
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
      await db.delete('productos', where: 'id_usuario = ?', whereArgs: [idUsuario]);
      for (var item in data['message']) {
        await db.insert('productos', item, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  static Future<void> obtenerEstablecimientos() async {
    try {
      final auth = await _getAuth();
      final token = auth['token'];
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;
      final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerEstablecimientos");
      final idUsuario = await DatabaseHelper.obtenerIdUsuarioActual();
      print("Enviando solicitud a: $url");
      print("Token: $token");
      print("RUC: $ruc");

      final response = await http.post(
        url,
        body: jsonEncode({"ruc": ruc}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
      );

      print("Código de respuesta: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Respuesta decodificada: $data"); 
        await db.delete('establecimientos', where: 'id_usuario = ?', whereArgs: [idUsuario]);
        for (var item in data['message']) {
          print("Insertando establecimiento: $item");
          await db.insert('establecimientos', item, conflictAlgorithm: ConflictAlgorithm.replace);
        }

        print("Todos los establecimientos fueron insertados correctamente.");
      } else {
        print("Error en la respuesta: ${response.body}");
      }
    } catch (e, stacktrace) {
      print("Error al obtener establecimientos: $e");
      print("Stacktrace: $stacktrace");
    }
  }

  static Future<void> obtenerPuntosVenta() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerPuntosVenta");
    final idUsuario = await DatabaseHelper.obtenerIdUsuarioActual();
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
      await db.delete('puntos_venta', where: 'id_usuario = ?', whereArgs: [idUsuario]);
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
    final idUsuario = await DatabaseHelper.obtenerIdUsuarioActual();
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
      await db.delete('facturas', where: 'id_usuario = ?', whereArgs: [idUsuario]);
      for (var item in data['message']) {
        item.remove('cliente'); // 👈 Eliminar el nodo no compatible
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