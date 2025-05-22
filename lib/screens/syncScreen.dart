// sync_screen.dart
import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'drawer_menu.dart';
import 'package:facturador_app/config.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  void mostrarDialogoCarga(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text("Sincronizando...", style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> sincronizarTodo(BuildContext context) async {
    mostrarDialogoCarga(context);
    try {
      await obtenerClientes();
      await obtenerProductos();
      await obtenerFormasPago();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Sincronización completada")),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> obtenerClientes() async {
    final auth = await _getAuth();
    final token = auth['token'];
    final ruc = auth['ruc'];
    final db = await DatabaseHelper.database;

    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerClientes");
    final response = await http.post(
      url,
      body: jsonEncode({"ruc": ruc, "ver_eliminados": false}),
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

  Future<void> obtenerProductos() async {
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

  Future<void> obtenerFormasPago() async {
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

  Future<void> mostrarDatos(BuildContext context, String tabla) async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> data = await db.query(tabla, limit: 10);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Datos de $tabla"),
        content: data.isEmpty
            ? Text("Sin datos.")
            : SizedBox(
                width: double.maxFinite,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: data.length,
                  separatorBuilder: (_, __) => Divider(),
                  itemBuilder: (_, index) {
                    final row = data[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: row.entries.map((e) {
                        return Text("${e.key}: ${e.value}", style: TextStyle(fontSize: 14));
                      }).toList(),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            child: Text("Cerrar"),
            onPressed: () => Navigator.of(context).pop(),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      appBar: AppBar(title: Text("Sincronización")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.sync),
              label: Text("Sincronizar TODO"),
              onPressed: () => sincronizarTodo(context),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.group),
                    label: Text("Clientes"),
                    onPressed: () => obtenerClientes().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Clientes sincronizados")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "clientes"),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.inventory),
                    label: Text("Productos"),
                    onPressed: () => obtenerProductos().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Productos sincronizados")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "productos"),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.payment),
                    label: Text("Formas Pago"),
                    onPressed: () => obtenerFormasPago().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Formas de pago sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "formas_pago"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
