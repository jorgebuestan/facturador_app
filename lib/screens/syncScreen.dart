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
      await obtenerEstablecimientos();
      await obtenerPuntosVenta();
      await obtenerFormasPago();
      await obtenerActividadesEconomicas();
      await obtenerProvincias();
      await obtenerCantones();
      await obtenerFacturas();
      await obtenerNotasCredito();
      await obtenerGuiasRemision();
      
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

  Future<void> obtenerEstablecimientos() async {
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

  Future<void> obtenerActividadesEconomicas() async {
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

  Future<void> obtenerProvincias() async {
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

  Future<void> obtenerCantones() async {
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

  Future<void> obtenerPuntosVenta() async {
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

  Future<void> obtenerFacturas() async {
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

  Future<void> obtenerNotasCredito() async {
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

  Future<void> obtenerGuiasRemision() async {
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
  
  Future<void> mostrarDatos(BuildContext context, String tabla) async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> data = await db.query(tabla, limit: 10);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Datos de $tabla"),
        content: data.isEmpty
            ? Text("Sin registros.")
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
                    label: Text("Establecimientos"),
                    onPressed: () => obtenerEstablecimientos().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Establecimientos sincronizados")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "establecimientos"),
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
                    label: Text("Actividades Económicas"),
                    onPressed: () => obtenerActividadesEconomicas().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Actividades económicas sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "actividades_economicas"),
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
                    label: Text("Provincias"),
                    onPressed: () => obtenerProvincias().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Provincias sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "provincias"),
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
                    label: Text("Cantones"),
                    onPressed: () => obtenerCantones().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Cantones sincronizados")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "cantones"),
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
                    label: Text("Puntos de Venta"),
                    onPressed: () => obtenerPuntosVenta().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Puntos de venta sincronizados")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "puntos_venta"),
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
                    label: Text("Formas de Pago"),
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
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.payment),
                    label: Text("Facturas"),
                    onPressed: () => obtenerFacturas().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Facturas sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "facturas"),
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
                    label: Text("Notas de Crédito"),
                    onPressed: () => obtenerNotasCredito().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Notas de crédito sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "notas_credito"),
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
                    label: Text("Guías de Remisión"),
                    onPressed: () => obtenerGuiasRemision().then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Guías de remisión sincronizadas")));
                    }),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.visibility),
                    label: Text("Ver"),
                    onPressed: () => mostrarDatos(context, "guias_remision"),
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