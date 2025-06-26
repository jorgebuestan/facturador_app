import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'helpers/DatabaseHelper.dart';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../dashboard/widgets/drawer_menu.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'dashboard_screen.dart';
import 'package:facturador_app/features/screens/helpers/api_helper.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  void _mostrarDialogoCarga(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(mensaje, style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _sincronizarTodo(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando todo...");
    try {
      await _obtenerClientes(context);
      await _obtenerProductos(context);
      await _obtenerEstablecimientos(context);
      await _obtenerPuntosVenta(context);
      await _obtenerFormasPago(context);
      await _obtenerActividadesEconomicas(context);
      await _obtenerProvincias(context);
      await _obtenerCantones(context);
      await _obtenerFacturas(context);
      await _obtenerNotasCredito(context);
      await _obtenerGuiasRemision(context);

      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Sincronización completada")));
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _obtenerClientes(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando clientes...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerClientes",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var cliente in result.data['message']) {
          await db.insert(
            'clientes',
            cliente,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Clientes sincronizados")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar clientes: $e")),
      );
    }
  }

  Future<void> _obtenerProductos(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando productos...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerProductos",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'productos',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Productos sincronizados")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar productos: $e")),
      );
    }
  }

  Future<void> _obtenerEstablecimientos(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando establecimientos...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerEstablecimientos",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'establecimientos',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Establecimientos sincronizados")),
        );
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar establecimientos: $e")),
      );
    }
  }

  Future<void> _obtenerActividadesEconomicas(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando actividades económicas...");
    try {
      final db = await DatabaseHelper.database;
      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerActividadesEconomicas",
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'actividades_economicas',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Actividades económicas sincronizadas")),
        );
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al sincronizar actividades económicas: $e"),
        ),
      );
    }
  }

  Future<void> _obtenerProvincias(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando provincias...");
    try {
      final db = await DatabaseHelper.database;
      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerProvincias",
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'provincias',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Provincias sincronizadas")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar provincias: $e")),
      );
    }
  }

  Future<void> _obtenerCantones(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando cantones...");
    try {
      final db = await DatabaseHelper.database;
      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerCantones",
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'cantones',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Cantones sincronizados")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar cantones: $e")),
      );
    }
  }

  Future<void> _obtenerPuntosVenta(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando puntos de venta...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerPuntosVenta",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'puntos_venta',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Puntos de venta sincronizados")),
        );
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar puntos de venta: $e")),
      );
    }
  }

  Future<void> _obtenerFormasPago(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando formas de pago...");
    try {
      final db = await DatabaseHelper.database;
      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ObtenerFormasPago",
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['data']) {
          await db.insert(
            'formas_pago',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Formas de pago sincronizadas")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar formas de pago: $e")),
      );
    }
  }

  Future<void> _obtenerFacturas(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando facturas...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/BuscarFacturas",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'facturas',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Facturas sincronizadas")));
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar facturas: $e")),
      );
    }
  }

  Future<void> _obtenerNotasCredito(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando notas de crédito...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/BuscarNotasCredito",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'notas_credito',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Notas de crédito sincronizadas")),
        );
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar notas de crédito: $e")),
      );
    }
  }

  Future<void> _obtenerGuiasRemision(BuildContext context) async {
    _mostrarDialogoCarga(context, "Sincronizando guías de remisión...");
    try {
      final auth = await _getAuth();
      final ruc = auth['ruc'];
      final db = await DatabaseHelper.database;

      final result = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/BuscarGuiasRemision",
        body: jsonEncode({"ruc": ruc}),
      );

      Navigator.of(context).pop();

      if (result.success) {
        for (var item in result.data['message']) {
          await db.insert(
            'guias_remision',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Guías de remisión sincronizadas")),
        );
      } else {
        _mostrarErrorDialog(context, result.errorTitle, result.errorMessage);
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al sincronizar guías de remisión: $e")),
      );
    }
  }

  void _mostrarErrorDialog(
    BuildContext context,
    String? title,
    String? message,
  ) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title ?? "Error"),
            content: Text(message ?? "Ocurrió un error inesperado."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text("Aceptar"),
              ),
            ],
          ),
    );
  }

  Future<void> _mostrarDatos(BuildContext context, String tabla) async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> data = await db.query(tabla, limit: 10);

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text("Datos de $tabla"),
            content:
                data.isEmpty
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
                            children:
                                row.entries.map((e) {
                                  return Text(
                                    "${e.key}: ${e.value}",
                                    style: TextStyle(fontSize: 14),
                                  );
                                }).toList(),
                          );
                        },
                      ),
                    ),
            actions: [
              TextButton(
                child: Text("Cerrar"),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      {
        'title': 'Clientes',
        'icon': Icons.group,
        'syncFunction': _obtenerClientes,
        'tableName': 'clientes',
      },
      {
        'title': 'Productos',
        'icon': Icons.inventory,
        'syncFunction': _obtenerProductos,
        'tableName': 'productos',
      },
      {
        'title': 'Establecimientos',
        'icon': Icons.store,
        'syncFunction': _obtenerEstablecimientos,
        'tableName': 'establecimientos',
      },
      {
        'title': 'Puntos de Venta',
        'icon': Icons.point_of_sale,
        'syncFunction': _obtenerPuntosVenta,
        'tableName': 'puntos_venta',
      },
      {
        'title': 'Formas de Pago',
        'icon': Icons.payment,
        'syncFunction': _obtenerFormasPago,
        'tableName': 'formas_pago',
      },
      {
        'title': 'Actividades económicas',
        'icon': Icons.work,
        'syncFunction': _obtenerActividadesEconomicas,
        'tableName': 'actividades_economicas',
      },
      {
        'title': 'Provincias',
        'icon': Icons.map,
        'syncFunction': _obtenerProvincias,
        'tableName': 'provincias',
      },
      {
        'title': 'Cantones',
        'icon': Icons.location_city,
        'syncFunction': _obtenerCantones,
        'tableName': 'cantones',
      },
      {
        'title': 'Facturas',
        'icon': Icons.receipt,
        'syncFunction': _obtenerFacturas,
        'tableName': 'facturas',
      },
      {
        'title': 'Notas de Crédito',
        'icon': Icons.credit_card,
        'syncFunction': _obtenerNotasCredito,
        'tableName': 'notas_credito',
      },
      {
        'title': 'Guías de Remisión',
        'icon': Icons.local_shipping,
        'syncFunction': _obtenerGuiasRemision,
        'tableName': 'guias_remision',
      },
    ];

    return Scaffold(
      drawer: DrawerMenu(),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Encabezado personalizado
            Container(
              color: Color(0xFF090452),
              padding: EdgeInsets.only(
                top: 12,
                bottom: 12,
                left: 16,
                right: 16,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => DashboardScreen()),
                        ),
                  ),
                  Text(
                    'Sincronización',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Image.asset(
                      'assets/images/ayuda.png',
                      width: 24,
                      height: 24,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CustomButton(
                      text: 'SINCRONIZAR TODO',
                      backgroundColor: Color(0xFFFF9600),
                      textColor: Colors.white,
                      onPressed: () => _sincronizarTodo(context),
                      fontSize: 16,
                      isBold: true,
                    ),
                    SizedBox(height: 24),
                    Expanded(
                      child: ListView.separated(
                        itemCount: options.length,
                        separatorBuilder: (_, __) => SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final opt = options[index];
                          return Row(
                            children: [
                              // Botón de sincronizar
                              Expanded(
                                flex: 7,
                                child: CustomButton(
                                  text: _truncateWithEllipsis(
                                    opt['title'] as String,
                                    22,
                                  ),
                                  backgroundColor: Color(0xFFCDE3FF),
                                  textColor: Color(0xFF090452),
                                  icon: opt['icon'] as IconData?,
                                  onPressed:
                                      () => (opt['syncFunction']
                                          as Future<void> Function(
                                            BuildContext,
                                          ))(context),
                                  fontSize: 15,
                                  isBold: true, // <--- NEGRITA!
                                ),
                              ),
                              SizedBox(width: 12),
                              // Botón Custom para el Ojo
                              Expanded(
                                flex: 2,
                                child: CustomButton(
                                  text: '',
                                  icon: Icons.visibility,
                                  backgroundColor: Color(0xFFEDF2FA),
                                  textColor: Color(0xFF090452),
                                  onPressed:
                                      () => _mostrarDatos(
                                        context,
                                        opt['tableName']! as String,
                                      ),
                                  isBold: true,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _truncateWithEllipsis(String text, int maxLength) {
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength - 3)}...';
  }
}
