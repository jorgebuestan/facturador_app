import 'dart:convert'; 
import 'package:http/http.dart' as http;
import '../helpers/DatabaseHelper.dart';
import 'package:facturador_app/config.dart';

class SyncService {
  static Future<void> actualizarTransacciones() async {
    final db = await DatabaseHelper.database;

    //print('🔍 Obteniendo usuario para actualizar transacciones...');
    final authResult = await db.query('auth', limit: 1);

    if (authResult.isEmpty) {
      //print('❌ auth vacío. No hay usuario en SQLite para actualizar.');
      return;
    }

    final user = authResult.first;
    final ruc = user['ruc'];
    final token = user['token'];
    //print('🧾 Usuario encontrado. RUC: $ruc');

    try {
      final uri = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerTransacciones");
      //print('📤 Enviando a ObtenerTransacciones...');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'ruc': ruc}),
      );

      //print('📥 Respuesta ObtenerTransacciones: ${response.statusCode} => ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final transaccionesDisponibles = data['transacciones_disponibles'];
        final transaccionesTotales = data['transacciones_totales'];
        final transaccionesConsumidas = data['transacciones_consumidas'];

        //print('🔢 Transacciones recibidas: disponibles=$transaccionesDisponibles, totales=$transaccionesTotales, consumidas=$transaccionesConsumidas');

        await db.update(
          'auth',
          {
            'transacciones_disponibles': transaccionesDisponibles,
            'transacciones_totales': transaccionesTotales,
            'transacciones_consumidas': transaccionesConsumidas,
          },
          where: 'id = ?',
          whereArgs: [user['id']],
        );

        //print('🟢 auth actualizado. Filas afectadas: $result');
      } else {
        //print('❌ Error HTTP en ObtenerTransacciones: ${response.statusCode}');
        //print('➡️ Cuerpo: ${response.body}');
      }
    } catch (e) {
      //print('❌ Excepción al llamar a ObtenerTransacciones: $e');
    }
  }
}
