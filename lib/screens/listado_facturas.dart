import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import 'drawer_menu.dart';
import 'pdf_viewer_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:facturador_app/config.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ListadoFacturasScreen extends StatefulWidget {
  @override
  _ListadoFacturasScreenState createState() => _ListadoFacturasScreenState();
}

class _ListadoFacturasScreenState extends State<ListadoFacturasScreen> {
  List<Map<String, dynamic>> facturas = [];
    final Map<int, String> estadoDocumentoDescripcion = {
    1: 'PENDIENTE',
    2: 'EN PROCESO SRI',
    3: 'ENVIADA SRI',
    4: 'AUTORIZADA',
    5: 'DEVUELTA',
    6: 'RECHAZADA',
    7: 'ANULADA',
  };

  @override
  void initState() {
    super.initState();
    cargarFacturas();
  }

  Future<void> cargarFacturas() async {
  final db = await DatabaseHelper.database;
  final result = await db.rawQuery('''
    SELECT f.*, 
          CASE 
            WHEN c.id_tipo_documento = 2 THEN c.razon_social 
            ELSE (c.nombres || ' ' || c.apellidos)
          END AS nombre_cliente
    FROM facturas f
    LEFT JOIN clientes c ON c.id = f.id_cliente
    ORDER BY 
      DATE(f.fecha_factura) DESC,
      CAST(f.numero_establecimiento AS INTEGER) DESC,
      CAST(f.numero_punto_venta AS INTEGER) DESC,
      CAST(f.secuencia AS INTEGER) DESC
  ''');
  setState(() => facturas = result);
}

  Future<Map<String, dynamic>?> obtenerProductoDesdeSQLite(int idProducto) async {
    final db = await DatabaseHelper.database; // NOT .instance
    final result = await db.query(
      'productos',
      where: 'id = ?',
      whereArgs: [idProducto],
      limit: 1,
    );
    if (result.isEmpty) {
    print('Producto no encontrado: ID $idProducto');
      return null;
    }
    print('Producto encontrado: ${result.first}');
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> mostrarDetalleFactura(int idFactura) async {
    final db = await DatabaseHelper.database;
    final detalleLocal = await db.query(
      'facturas_detalle',
      where: 'id_factura = ?',
      whereArgs: [idFactura],
    );
    final factura = await db.query('facturas', where: 'id = ?', whereArgs: [idFactura], limit: 1);

    List<Map<String, dynamic>> detalles = detalleLocal;

    if (detalleLocal.isEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text('Sincronizando detalle desde API...')),
            ],
          ),
        ),
      );

      try {
        final authData = await db.query('auth', limit: 1);
        final ruc = authData.isNotEmpty ? authData.first['ruc'] : null;
        final token = authData.isNotEmpty ? authData.first['token'] : null;

        
        if (ruc != null && token != null && factura.isNotEmpty) {
          final f = factura.first;

          final uri = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerDetalleFactura");
          final response = await http.post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode({
              'ruc': ruc,
              'numero_establecimiento': f['numero_establecimiento'],
              'numero_punto_venta': f['numero_punto_venta'],
              'numero_secuencial': f['secuencia'],
            }),
          );

          print('STATUS CODE: ${response.statusCode}');
          print('BODY: ${response.body}');
          print('HEADERS: ${response.headers}');

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['CodigoError'] == 200 && data.containsKey('0') && data['0'] is List) {
              detalles = List<Map<String, dynamic>>.from(data['0']);

              for (var d in detalles) {
                await db.insert('facturas_detalle', {
                  'id_factura': idFactura,
                  'id_producto': d['id_producto'] ?? 0,
                  'descripcion_producto': d['descripcion_producto'] ?? '',
                  'id_cantidad_iva': d['id_cantidad_iva'] ?? 0,
                  'codigo_ice': d['codigo_ice'] ?? '',
                  'cantidad_producto': d['cantidad_producto'] ?? 0,
                  'precio_individual': d['precio_individual'] ?? 0,
                  'valor_iva': d['valor_iva'] ?? 0,
                  'descuento': d['descuento'] ?? 0,
                  'subtotal': d['subtotal'] ?? 0,
                  'valor_ice': d['valor_ice'] ?? 0,
                  'created_at': DateTime.now().toIso8601String(),
                  'updated_at': DateTime.now().toIso8601String(),
                });
              }
            }
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al sincronizar detalle: $e')),
        );
      }

      Navigator.of(context).pop();
    }

   showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Detalle de Factura'),
              if (factura.isNotEmpty && factura.first['secuencia'] != null)
                Text(
                  '${(factura.first['numero_establecimiento'] ?? '').toString().padLeft(3, '0')}-'
                  '${(factura.first['numero_punto_venta'] ?? '').toString().padLeft(3, '0')}-'
                  '${(factura.first['secuencia'] ?? '').toString().padLeft(9, '0')}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.of(context).size.height * 0.6, // altura máxima
            child: detalles.isEmpty
                ? Center(child: Text('No hay detalles disponibles.'))
                : SingleChildScrollView(
                    child: Column(
                      children: detalles.map((item) {
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 6),
                          elevation: 3,
                          child: FutureBuilder<Map<String, dynamic>?>(
                            future: obtenerProductoDesdeSQLite(item['id_producto']),
                            builder: (context, snapshot) {
                              final descripcion = snapshot.data?['descripcion_producto']?.toString().trim().isNotEmpty == true
                            ? snapshot.data!['descripcion_producto']
                            : snapshot.data?['descripcion']?.toString() ?? 'Producto #${item['id_producto']}';

                              return Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      descripcion.toUpperCase(),
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    SizedBox(height: 6),
                                    buildRow('Cantidad:', '${item['cantidad_producto']}'),
                                    buildRow('Precio:', '\$${item['precio_individual']}'),
                                    buildRow('Descuento:', '\$${item['descuento']}'),
                                    buildRow('IVA:', '\$${item['valor_iva']}'),
                                    buildRow('Subtotal:', '\$${item['subtotal']}'),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cerrar')),
          ],
        ),
      );
  }


  Future<void> actualizarEstadoFactura(Map<String, dynamic> factura) async {
  final db = await DatabaseHelper.database;
  final authData = await db.query('auth', limit: 1);
  final ruc = authData.isNotEmpty ? authData.first['ruc'] : null;
  final token = authData.isNotEmpty ? authData.first['token'] : null;

  if (ruc == null || token == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Token o RUC no disponibles')),
    );
    return;
  }

  final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerDetalleFactura"),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    },
    body: jsonEncode({
      'ruc': ruc,
      'numero_establecimiento': factura['numero_establecimiento'],
      'numero_punto_venta': factura['numero_punto_venta'],
      'numero_secuencial': factura['secuencia'],
    }),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['CodigoError'] == 200 && data['message'] != null) {
      final f = data['message'];

      await db.update('facturas', {
        'firmado': f['firmado'] ?? 0,
        'id_estado_documento': f['id_estado_documento'] ?? 0,
        'autorizacion': f['autorizacion'] ?? '',
        'updated_at': DateTime.now().toIso8601String(),
      }, where: 'id = ?', whereArgs: [factura['id']]);

      print('🔄 Estado actualizado desde API: ${f['id_estado_documento']}');
      await cargarFacturas();

      // 🔄 Volver a obtener la factura actualizada desde DB para asegurar secuencia correcta
      final fActualizada = await db.query(
        'facturas',
        where: 'id = ?',
        whereArgs: [factura['id']],
        limit: 1,
      );

      if (fActualizada.isNotEmpty) {
        final nuevoEstado = fActualizada.first['id_estado_documento'];
        if (nuevoEstado != null && [1, 2, 3].contains(nuevoEstado)) {
          // Solo vuelve a intentar si el estado aún está pendiente, en proceso o enviada
          await actualizarEstadoFactura(fActualizada.first);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Estado actualizado')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ ${data['DescripcionError']}')),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error HTTP: ${response.statusCode}')),
    );
  }
}

  double getIVA(double base, double porcentaje) {
  return double.parse((base * porcentaje).toStringAsFixed(2));
}

double getPorcentajeIVA(int idCantidadIva) {
  switch (idCantidadIva) {
    case 1: return 0.0;
    case 2: return 0.12;
    case 3: return 0.14;
    case 4: return 0.15;
    case 5: return 0.05;
    case 6: return 0.00;
    case 7: return 0.00;
    case 8: return 0.08;
    case 9: return 0.13;
    default: return 0.0;
  }
}

double redondearPHP(double valor) {
  return (valor * 100).round() / 100;
}

Future<void> enviarFacturaAlSRI(Map<String, dynamic> factura) async {
  final db = await DatabaseHelper.database;
  final authData = await db.query('auth', limit: 1);
  final ruc = authData.isNotEmpty ? authData.first['ruc'] : null;
  final token = authData.isNotEmpty ? authData.first['token'] : null;

  final detalles = await db.query('facturas_detalle', where: 'id_factura = ?', whereArgs: [factura['id']]);
  if (ruc == null || token == null || detalles.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No se pudo enviar: datos incompletos')),
    );
    return;
  }

  final productos = detalles.map((d) {
    final precio = double.tryParse(d['precio_individual'].toString()) ?? 0.0;
    final cantidad = double.tryParse(d['cantidad_producto'].toString()) ?? 0.0;
    final descuento = double.tryParse(d['descuento'].toString()) ?? 0.0;
    final idIva = int.tryParse(d['id_cantidad_iva'].toString()) ?? 1;

    final porcentajeIva = getPorcentajeIVA(idIva);
    final base = precio * cantidad;
    final iva = redondearPHP(base * porcentajeIva);
    final total = redondearPHP(base + iva - descuento);

    return {
      'id': d['id_producto'],
      'cantidad': cantidad,
      'precio': precio,
      'total_iva': porcentajeIva,
      'precio_total': total,
      'descuento': descuento,
      'descripcion_adicional': '',
      'id_cantidad_iva': idIva,
    };
  }).toList();
    
  final fechaFormateada = DateTime.parse(factura['fecha_factura']).toIso8601String().split('T').first;

  final cliente = await db.query(
    'clientes',
    where: 'id = ?',
    whereArgs: [factura['id_cliente']],
    limit: 1,
  );

  final documentoCliente = cliente.isNotEmpty ? cliente.first['documento'] : null;

  if (documentoCliente == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ No se encontró documento del cliente.')),
    );
    return;
  }

  final body = {
    'ruc': ruc,
    'documento_cliente': documentoCliente,
    'numero_establecimiento': factura['numero_establecimiento'],
    'numero_punto_venta': factura['numero_punto_venta'],
    'fecha_emision': fechaFormateada,
    'id_forma_pago': factura['id_forma_pago'],
    'observaciones':  factura['observaciones'],
    'productos': jsonEncode(productos),
  };

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Enviando factura al SRI...')),
  );

  print('📤 Enviando body: ${jsonEncode(body)}');

  final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/api/movil/CrearFactura"),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    },
    body: jsonEncode(body),
  );

  print('📥 Respuesta CrearFactura: ${response.statusCode} => ${response.body}');

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['CodigoError'] == 200 && data['data']?['factura'] != null) {
      final facturaCreada = data['data']['factura'];

      await db.update('facturas', {
        'autorizacion': facturaCreada['autorizacion'],
        'secuencia': facturaCreada['secuencia'],
      }, where: 'id = ?', whereArgs: [factura['id']]);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Factura enviada, procesando...')),
      );

      final procesarBody = {
        'ruc': ruc,
        'numero_establecimiento': factura['numero_establecimiento'],
        'numero_punto_venta': factura['numero_punto_venta'],
        'numero_secuencial': facturaCreada['secuencia'],
        'accion': 1,
        'motivo_anulacion': 'Envío al SRI'
      };

      print('📤 Enviando ProcesarFactura: ${jsonEncode(procesarBody)}');

      final procesarResponse = await http.post(
        Uri.parse("${AppConfig.baseUrl}/api/movil/ProcesarFactura"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode(procesarBody),
      );

      print('📥 Respuesta ProcesarFactura: ${procesarResponse.statusCode} => ${procesarResponse.body}');

      if (procesarResponse.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Factura firmada. Enviando al SRI...')),
        );

        // Segundo envío con acción = 2
        final segundaAccion = {
          'ruc': ruc,
          'numero_establecimiento': factura['numero_establecimiento'],
          'numero_punto_venta': factura['numero_punto_venta'],
          'numero_secuencial': facturaCreada['secuencia'],
          'accion': 2,
          'motivo_anulacion': 'Envío al SRI'
        };

        print('📤 Enviando segunda acción: ${jsonEncode(segundaAccion)}');

        final segundaRespuesta = await http.post(
          Uri.parse("${AppConfig.baseUrl}/api/movil/ProcesarFactura"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token'
          },
          body: jsonEncode(segundaAccion),
        );

        print('📥 Respuesta segunda acción: ${segundaRespuesta.statusCode} => ${segundaRespuesta.body}');

        if (segundaRespuesta.statusCode == 200) {

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Factura enviada al SRI, actualizando estado...')),
          );

          final detalleResponse = await http.post(
            Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerDetalleFactura"),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode({
              'ruc': ruc,
              'numero_establecimiento': factura['numero_establecimiento'],
              'numero_punto_venta': factura['numero_punto_venta'],
              'numero_secuencial': facturaCreada['secuencia'], // ✅ usar secuencia real creada
            }),
          );

          if (detalleResponse.statusCode == 200) {
            final detalleData = jsonDecode(detalleResponse.body);
            if (detalleData['CodigoError'] == 200 && detalleData['message'] != null) {
              final f = detalleData['message'];

              await db.update('facturas', {
                'firmado': f['firmado'] ?? 0,
                'id_estado_documento': f['id_estado_documento'] ?? 0,
                'autorizacion': f['autorizacion'] ?? '',
                'updated_at': DateTime.now().toIso8601String(),
              }, where: 'id = ?', whereArgs: [factura['id']]);

              print('✅ Estado actualizado desde API: estado=${f['id_estado_documento']} firmado=${f['firmado']}');

 

                // Obtener el usuario actual de la tabla auth
                print('🔍 Obteniendo usuario para actualizar transacciones...');
                final authResult = await db.query('auth', limit: 1);

                if (authResult.isEmpty) {
                  print('❌ auth vacío. No hay usuario en SQLite para actualizar.');
                  return;
                }

                final user = authResult.first;
                final ruc = user['ruc'];
                final token = user['token'];
                print('🧾 Usuario encontrado. RUC: $ruc');

                try {
                  final uri = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerTransacciones");
                  print('📤 Enviando a ObtenerTransacciones...');

                  final response = await http.post(
                    uri,
                    headers: {
                      'Content-Type': 'application/json',
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode({'ruc': ruc}),
                  );

                  print('📥 Respuesta ObtenerTransacciones: ${response.statusCode} => ${response.body}');

                  if (response.statusCode == 200) {
                    final data = jsonDecode(response.body);

                    final transaccionesDisponibles = data['transacciones_disponibles'];
                    final transaccionesTotales = data['transacciones_totales'];
                    final transaccionesConsumidas = data['transacciones_consumidas'];

                    print('🔢 Transacciones recibidas: disponibles=$transaccionesDisponibles, totales=$transaccionesTotales, consumidas=$transaccionesConsumidas');

                    final result = await db.update(
                      'auth',
                      {
                        'transacciones_disponibles': transaccionesDisponibles,
                        'transacciones_totales': transaccionesTotales,
                        'transacciones_consumidas': transaccionesConsumidas,
                      },
                      where: 'id = ?',
                      whereArgs: [user['id']],
                    );

                    print('🟢 auth actualizado. Filas afectadas: $result');
                  } else {
                    print('❌ Error HTTP en ObtenerTransacciones: ${response.statusCode}');
                    print('➡️ Cuerpo: ${response.body}');
                  }
                } catch (e) {
                  print('❌ Excepción al llamar a ObtenerTransacciones: $e');
                }
  
              // ✅ Refrescar la lista
             print('🔁 Llamando a cargarFacturas()...');
              await cargarFacturas();

              final estadoDesc = estadoDocumentoDescripcion[f['id_estado_documento']] ?? 'Desconocido';
              print('✅ Estado actualizado: $estadoDesc');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✅ Estado actualizado: $estadoDesc')),
              );
 
            } else {
              print('⚠️ Error lógico al consultar detalle: ${detalleData['DescripcionError']}');
            }
          } else {
            print('❌ Error HTTP al consultar detalle: ${detalleResponse.statusCode}');
          }

          if (detalleResponse.statusCode == 200) {
            final detalleData = jsonDecode(detalleResponse.body);
            if (detalleData['CodigoError'] == 200 && detalleData['message'] != null) {
              final f = detalleData['message'];

              await db.update('facturas', {
                'firmado': f['firmado'] ?? 0,
                'id_estado_documento': f['id_estado_documento'] ?? 0,
                'autorizacion': f['autorizacion'] ?? '',
                'updated_at': DateTime.now().toIso8601String(),
              }, where: 'id = ?', whereArgs: [factura['id']]);

              print('✅ Estado actualizado desde API: estado=${f['id_estado_documento']} firmado=${f['firmado']}');
            } else {
              print('⚠️ Error lógico al consultar detalle: ${detalleData['DescripcionError']}');
            }
          } else {
            print('❌ Error HTTP al consultar detalle: ${detalleResponse.statusCode}');
          }

          await cargarFacturas();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('⚠️ Hubo un problema al enviar la factura al SRI')),
          );
        }

        await cargarFacturas();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error al procesar factura.')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al crear factura: ${data['DescripcionError']}')),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error HTTP: ${response.statusCode}')),
    );
  }
}

Future<void> descargarRide(Map<String, dynamic> factura) async {
  print('📥 Iniciando descarga de RIDE...');

  final db = await DatabaseHelper.database;
  final authData = await db.query('auth', limit: 1);

  final ruc = authData.isNotEmpty ? authData.first['ruc'] : null;
  final token = authData.isNotEmpty ? authData.first['token'] : null;

  print('🔐 RUC: $ruc');
  final tokenStr = token?.toString(); // O: token as String?;
print('🟠 Token: ${tokenStr == null ? 'null' : (tokenStr.length > 10 ? tokenStr.substring(0, 10) + '...' : tokenStr)}');

  if (ruc == null || token == null) {
    print('❌ Error: No se encontró token o RUC');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ No hay token de autenticación')),
    );
    return;
  }

  final body = {
    'ruc': ruc,
    'id_tipo_comprobante': int.tryParse(factura['id_tipo_comprobante'].toString()),
    'numero_establecimiento': factura['numero_establecimiento'],
    'numero_punto_venta': factura['numero_punto_venta'],
    'numero_secuencial': factura['secuencia'],
  };

  print('📤 Body a enviar a /ObtenerRide: ${jsonEncode(body)}');

  final uri = Uri.parse("${AppConfig.baseUrl}/api/movil/ObtenerRide");

  try {
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(body),
    );

    print('📥 Respuesta HTTP ${response.statusCode}');
    print('📥 Cuerpo: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['CodigoError'] == 200 && data['message'] != null) {
        try {
          print('✅ Decodificando base64 del RIDE...');
          final bytes = base64Decode(data['message']);
          final fileName = 'RIDE-${factura['numero_establecimiento']}-${factura['numero_punto_venta']}-${factura['secuencia']}.pdf';

          final directory = Platform.isIOS
    ? await getApplicationDocumentsDirectory()
    : await getExternalStorageDirectory();
          if (directory == null) {
            print('❌ No se pudo acceder al almacenamiento externo.');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('❌ No se puede acceder al almacenamiento')),
            );
            return;
          }

          final path = '${directory.path}/$fileName';
          final file = File(path);
          await file.writeAsBytes(bytes);

          print('✅ RIDE guardado correctamente en: $path');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ RIDE descargado: $fileName')),
          );

          //OpenFile.open(path);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(filePath: path),
            ),
          );
        } catch (e) {
          print('❌ Error al escribir el archivo: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('⚠️ Error al guardar el PDF: $e')),
          );
        }
      } else {
        print('❌ Error lógico de la API: ${data['DescripcionError'] ?? 'sin descripción'}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: ${data['DescripcionError'] ?? 'Respuesta inesperada'}')),
        );
      }
    } else {
      print('❌ Error HTTP ${response.statusCode} al llamar al endpoint');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error HTTP: ${response.statusCode}')),
      );
    }
  } catch (e) {
    print('❌ Excepción en la solicitud HTTP: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error de red: $e')),
    );
  }
}


  String formatoFecha(String fechaCompleta) {
    try {
      return DateTime.parse(fechaCompleta).toIso8601String().split('T').first;
    } catch (_) {
      return fechaCompleta;
    }
  }

  Widget buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: TextStyle(fontSize: 15)),
          ),
          Expanded(
            flex: 5,
            child: Text(value, style: TextStyle(fontSize: 15), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/factura'),
        backgroundColor: Color(0xFFFF9600),
        child: Icon(Icons.add),
      ),
      body: Builder(
        builder: (context) => Column(
          children: [
            Container(
              color: Color(0xFF090452),
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, bottom: 12, left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Image.asset('assets/images/facplus_icon.png', height: 36),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Facturas Generadas',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 36),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: facturas.length,
                separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300, height: 1),
                itemBuilder: (_, i) {
                  final f = facturas[i];
                  final firmada = f['firmado'] == 1;
                  final tieneAutorizacion = f['autorizacion'] != null && f['autorizacion'].toString().isNotEmpty;

                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: ListTile(
                      title: Text(f['nombre_cliente']?.toString() ?? 'Sin nombre', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Fecha: ${formatoFecha(f['fecha_factura'])}'),
                          Text('Total: \$${(f['total_cobrar'] as num).toStringAsFixed(2)}'),
                          if (f['secuencia'] != null && f['secuencia'].toString().isNotEmpty)
                            Text(
                              'N°: ${f['numero_establecimiento'].toString().padLeft(3, '0')}-'
                              '${f['numero_punto_venta'].toString().padLeft(3, '0')}-'
                              '${f['secuencia'].toString().padLeft(9, '0')}',
                            ),
                          if (f['observaciones'] != null && f['observaciones'].toString().trim().isNotEmpty)
                            Text(
                              'Obs: ${f['observaciones']}',
                              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: Colors.black87),
                            ),
                        ],
                      ),
                      onTap: () => mostrarDetalleFactura(f['id']),
                     trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(
                          builder: (_) {
                            final estado = f['id_estado_documento'];
                            final firmada = f['firmado'] == 1;
                            final tieneAutorizacion = f['autorizacion'] != null && f['autorizacion'].toString().isNotEmpty;

                            Widget? icono;

                            if (estado == 4) {
                              icono = Icon(Icons.verified, color: Colors.green);
                            } else if (!firmada) {
                              icono = IconButton(
                                icon: Icon(Icons.send, color: Colors.orange),
                                tooltip: 'Enviar al SRI',
                                onPressed: () => enviarFacturaAlSRI(f),
                              );
                            } else if (firmada &&  [1, 2, 3].contains(estado)){
                              icono = IconButton(
                                icon: Icon(Icons.refresh, color: Colors.orange),
                                tooltip: 'Actualizar estado',
                                onPressed: () => actualizarEstadoFactura(f),
                              );
                            } else if (estado == 5 || estado == 6) {
                              icono = IconButton(
                                icon: Icon(Icons.close, color: Colors.red),
                                tooltip: 'Ver motivo de rechazo',
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('⚠️ La factura fue rechazada o devuelta por el SRI')),
                                  );
                                },
                              );
                            }

                            return Row(
                              children: [
                                if (icono != null) icono,
                                SizedBox(width: 4),
                                Text(
                                  estadoDocumentoDescripcion[estado] ?? 'Desconocido',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            );
                          },
                        ),
                        if (f['firmado'] == 1 && f['id_estado_documento'] == 4)
                          IconButton(
                            icon: Icon(Icons.picture_as_pdf, color: Colors.blue),
                            tooltip: 'Descargar RIDE',
                            onPressed: () => descargarRide(f),
                          ),
                      ],
                    ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}