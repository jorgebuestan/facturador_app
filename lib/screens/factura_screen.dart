import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import '../widgets/cliente_modal.dart';
import '../widgets/editar_producto_modal.dart';
import 'listado_facturas.dart';
   
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:facturador_app/config.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class FacturaScreen extends StatefulWidget {
  @override
  _FacturaScreenState createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  Cliente? clienteSeleccionado;
  List<Producto> productos = [];
  List<Map<String, dynamic>> listaIvas = [];
  List<Map<String, dynamic>> puntosCombinados = [];
  int? puntoSeleccionadoId;
  List<Map<String, dynamic>> formasPago = [];
  int? formaPagoSeleccionadaId;
  DateTime fechaFactura = DateTime.now();
  late TextEditingController observacionesController;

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
     print("🟢 initState ejecutado"); // <--- Confirmación
    cargarIvas();
    cargarPuntos();
    cargarFormasPago();
    observacionesController = TextEditingController();
  }

  @override
  void dispose() {
    observacionesController.dispose();
    super.dispose();
  }

  Future<void> cargarIvas() async {
    final db = await DatabaseHelper.database;
    final result = await db.query('cantidad_iva');
    setState(() {
      listaIvas = result;
    });
  }

  Future<void> cargarPuntos() async {
    final db = await DatabaseHelper.database;

    // Filtra por id_tipo_comprobante = 1
    final puntos = await db.query(
      'puntos_venta',
      where: 'id_tipo_comprobante = ?',
      whereArgs: [1],
    );

    setState(() {
      puntosCombinados = puntos;
      puntoSeleccionadoId = puntos.isNotEmpty
          ? int.tryParse(puntos.first['id'].toString())
          : null;
    });
  }

  Future<void> cargarFormasPago() async {
  final db = await DatabaseHelper.database;
  final result = await db.query('formas_pago');
  print("Formas de pago encontradas: $result");

  Map<String, Object?>? formaDefault;

  try {
    // Buscar la opción que contenga 'SIN UTILIZACIÓN' en la descripción
    formaDefault = result.firstWhere(
      (f) => f['descripcion']
          .toString()
          .toUpperCase()
          .contains('SIN UTILIZACIÓN'),
    );
  } catch (e) {
    formaDefault = null;
  }

  setState(() {
    formasPago = result;

    // Si encuentra la opción por defecto, la selecciona. Si no, toma la primera.
    if (formaDefault != null) {
      formaPagoSeleccionadaId = int.tryParse(formaDefault['id'].toString());
    } else if (result.isNotEmpty) {
      formaPagoSeleccionadaId = int.tryParse(result.first['id'].toString());
    } else {
      formaPagoSeleccionadaId = null;
    }
  });
}

  void agregarProducto(Producto producto) {
    setState(() => productos.add(producto));
  }

  double get subtotal => productos.fold(0, (s, p) => s + p.precio * p.cantidad);
  double get totalIva => productos.fold(0, (s, p) => s + p.valorIva);
  double get totalDescuento => productos.fold(0, (s, p) => s + p.descuento);
  double get total => productos.fold(0, (s, p) => s + p.totalConIva);

  void guardarFactura() async {
    final db = await DatabaseHelper.database;

    final puntoSeleccionado = puntosCombinados.firstWhere(
      (p) => p['id'] == puntoSeleccionadoId,
      orElse: () => {},
    );

    final formaPagoSeleccionado = formasPago.firstWhere(
      (p) => p['id'] == formaPagoSeleccionadaId,
      orElse: () => {},
    );

    if (clienteSeleccionado == null || productos.isEmpty || puntoSeleccionado.isEmpty || formaPagoSeleccionado.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    try {
      final facturaId = await db.insert('facturas', {
        'id_usuario': 1, // Ajusta según tu sistema de usuarios
        'id_tipo_comprobante': '01',
        'numero_establecimiento': puntoSeleccionado['numero_establecimiento'],
        'numero_punto_venta': puntoSeleccionado['numero_punto_venta'],
        'secuencia': null, // <-- Guardar como NULL
        'id_cliente': clienteSeleccionado!.id,
        'id_forma_pago': formaPagoSeleccionadaId,
        'subtotal': subtotal,
        'descuento': totalDescuento,
        'total_iva': totalIva,
        'total_ice': 0.0,
        'total_cobrar': total,
        'firmado': 0,
        'respuesta_sri': '',
        'id_estado_documento': 1,
        'autorizacion': '',
        'fecha_factura': fechaFactura.toIso8601String(),
        'observaciones': observacionesController.text.trim(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      for (final p in productos) {
        await db.insert('facturas_detalle', {
          'id_factura': facturaId,
          'id_producto': p.id, 
          'descripcion_producto': p.descripcion,
          'id_cantidad_iva': p.idCantidadIva,
          'codigo_ice': '',
          'cantidad_producto': p.cantidad,
          'precio_individual': p.precio,
          'valor_iva': p.valorIva,
          'descuento': p.descuento,
          'subtotal': p.subtotal,
          'valor_ice': 0.0,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Factura guardada localmente')),
      );

      // ✅ Obtener la factura recién creada para enviarla
      final factura = await db.query(
        'facturas',
        where: 'id = ?',
        whereArgs: [facturaId],
        limit: 1,
      );

      if (factura.isNotEmpty) {
        await enviarFacturaAlSRI(factura.first); // 👈 Envío automático
      }


      // Limpiar campos
      setState(() {
        productos.clear();
        clienteSeleccionado = null;
        formaPagoSeleccionadaId = null;
      });


       

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ListadoFacturasScreen()),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar factura: $e')),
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

    /*ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Enviando factura al SRI...')),
    );*/

    mostrarDialogoCargando(context, "Enviando factura al SRI...");
    
 

    print('📤 Enviando body: ${jsonEncode(body)}');

    final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/api/movil/CrearFactura"),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(body),
    );
    Navigator.pop(context);
    print('📥 Respuesta CrearFactura: ${response.statusCode} => ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['CodigoError'] == 200 && data['data']?['factura'] != null) {
        final facturaCreada = data['data']['factura'];

        await db.update('facturas', {
          'autorizacion': facturaCreada['autorizacion'],
          'secuencia': facturaCreada['secuencia'],
        }, where: 'id = ?', whereArgs: [factura['id']]);

        /*ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Factura enviada, procesando...')),
        );*/

        mostrarDialogoCargando(context, "Factura enviada, procesando..."); 
        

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
        Navigator.pop(context);
        print('📥 Respuesta ProcesarFactura: ${procesarResponse.statusCode} => ${procesarResponse.body}');

        if (procesarResponse.statusCode == 200) {
          /*ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Factura firmada. Enviando al SRI...')),
          );*/

          mostrarDialogoCargando(context, "✅ Factura firmada. Enviando al SRI..."); 
          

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
          Navigator.pop(context);
          print('📥 Respuesta segunda acción: ${segundaRespuesta.statusCode} => ${segundaRespuesta.body}');

          if (segundaRespuesta.statusCode == 200) {

            /*ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('✅ Factura enviada al SRI, actualizando estado...')),
            );*/

            mostrarDialogoCargando(context, "✅ Factura enviada al SRI, actualizando estado..."); 
            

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
            Navigator.pop(context);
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
    

                final estadoDesc = estadoDocumentoDescripcion[f['id_estado_documento']] ?? 'Desconocido';
                print('✅ Estado actualizado: $estadoDesc');
                /*ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✅ Estado actualizado: $estadoDesc')),
                );*/

                mostrarDialogoCargando(context, "✅ Estado actualizado de la Factura: $estadoDesc"); 
                Navigator.pop(context);
  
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
  
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('⚠️ Hubo un problema al enviar la factura al SRI')),
            );
          }
  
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

void mostrarDialogoCargando(BuildContext context, String mensaje) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                const SizedBox(width: 20),
                Expanded(child: Text(mensaje)),
              ],
            ),
          ),
        ),
      );
    },
  );
}

  void mostrarDesgloseFactura() {
  // Agrupar IVA por porcentaje (excluyendo IVA 0%)
  final Map<int, double> ivaAgrupado = {};
  for (final p in productos) {
    final porcentaje = (p.porcentajeIva * 100).round();
    if (porcentaje == 0) continue;
    ivaAgrupado.update(porcentaje, (value) => value + p.valorIva,
        ifAbsent: () => p.valorIva);
  }

  final totalCalculado = subtotal + totalIva - totalDescuento;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('Total de la Factura'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [Expanded(child: Text('Subtotal')), Text('\$${subtotal.toStringAsFixed(2)}')]),
          for (final entry in ivaAgrupado.entries)
            Row(children: [
              Expanded(child: Text('IVA ${entry.key}%')),
              Text('\$${entry.value.toStringAsFixed(2)}')
            ]),
          Row(children: [Expanded(child: Text('Descuento')), Text('\$${totalDescuento.toStringAsFixed(2)}')]),
          Divider(),
          Row(
            children: [
              Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
              Text('\$${totalCalculado.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cerrar')),
      ],
    ),
  );
}



  Future<bool> confirmarSalida() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Seguro que desea Salir?'),
        content: Text('Si sales, se perderán todos los datos ingresados.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Salir')),
        ],
      ),
    );
    return salir ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: confirmarSalida,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF090452),
          title: Text('Facturación'),
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                value: puntoSeleccionadoId,
                decoration: InputDecoration(labelText: 'Punto de Emisión', border: OutlineInputBorder()),
                items: puntosCombinados.map((p) {
                  final id = p['id'] as int;
                  final establecimiento = p['numero_establecimiento'].toString().padLeft(3, '0');
                  final punto = p['numero_punto_venta'].toString().padLeft(3, '0');
                  return DropdownMenuItem(
                    value: id,
                    child: Text('$establecimiento - $punto'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => puntoSeleccionadoId = value);
                },
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: formaPagoSeleccionadaId,
                decoration: InputDecoration(labelText: 'Forma de Pago', border: OutlineInputBorder(), ),
                isExpanded: true, // importante para evitar overflow
                selectedItemBuilder: (context) {
                  return formasPago.map((f) {
                    final descripcion = f['descripcion'].toString();
                    return ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 250),
                      child: Text(
                        descripcion,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    );
                  }).toList();
                },
                items: formasPago.map((f) {
                  final id = int.tryParse(f['id'].toString()) ?? 0;
                  final descripcion = f['descripcion'].toString();
                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text(descripcion), // se muestra completo en el menú abierto
                  );
                }).toList(),
                onChanged: (val) => setState(() => formaPagoSeleccionadaId = val),
              ),
              SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: fechaFactura,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(), // No permite fechas futuras
                    helpText: 'Selecciona la fecha de la factura',
                    locale: const Locale('es', 'ES'),
                  );
                  if (picked != null) {
                    setState(() {
                      fechaFactura = picked;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Fecha de Factura',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    '${fechaFactura.day.toString().padLeft(2, '0')}/${fechaFactura.month.toString().padLeft(2, '0')}/${fechaFactura.year}',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final cliente = await showDialog<Cliente>(
                    context: context,
                    builder: (_) => ClienteModal(),
                  );
                  if (cliente != null) setState(() => clienteSeleccionado = cliente);
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Cliente',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.search),
                  ),
                  child: Text(
                      clienteSeleccionado != null
                        ? (clienteSeleccionado!.razonSocial?.isNotEmpty == true
                            ? clienteSeleccionado!.razonSocial!
                            : "${clienteSeleccionado!.nombre} ${clienteSeleccionado!.apellido ?? ''}".trim())
                        : 'Seleccionar cliente',
                    ),
                ),
              ),
              SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: productos.length,
                itemBuilder: (_, i) {
                  final p = productos[i];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      title: Text(p.descripcion, style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cantidad: ${p.cantidad.toStringAsFixed(4)}'),
                          Text('Precio: \$${p.precio.toStringAsFixed(4)}'),
                          Text('Descuento: \$${p.descuento.toStringAsFixed(2)}'),
                          Text('IVA: ${(p.porcentajeIva * 100).toStringAsFixed(0)}%'),
                          Text('Total: \$${p.totalConIva.toStringAsFixed(2)}'),
                          if (p.descripcionAdicional != null && p.descripcionAdicional!.isNotEmpty)
                            Text('Descripción adicional: ${p.descripcionAdicional}'),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => productos.removeAt(i)),
                      ),
                      onTap: () async {
                        //final actualizado = await mostrarEditarProductoModal(context, p, listaIvas);
                        final actualizado = await mostrarEditarProductoModal(context, productos[i], listaIvas);
                        if (actualizado != null) {
                          setState(() => productos[i] = actualizado);
                        }
                      },
                    ),
                  );
                },
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.add),
                label: Text('Agregar Producto'),
                onPressed: () async {
                  final db = await DatabaseHelper.database;
                  final data = await db.query('productos');

                  List<Map<String, dynamic>> listaFiltrada = List.from(data);
                  TextEditingController controller = TextEditingController();

                  showDialog(
                    context: context,
                    builder: (_) => StatefulBuilder(
                      builder: (context, setStateDialog) => AlertDialog(
                        title: Text('Selecciona un producto'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: controller,
                              decoration: InputDecoration(
                                hintText: 'Buscar producto...',
                                prefixIcon: Icon(Icons.search),
                              ),
                              onChanged: (value) {
                                setStateDialog(() {
                                  listaFiltrada = data.where((item) {
                                    final descripcion = item['descripcion'].toString().toLowerCase();
                                    return descripcion.contains(value.toLowerCase());
                                  }).toList();
                                });
                              },
                            ),
                            SizedBox(height: 10),
                            SizedBox(
                              height: 300, // altura fija para evitar el crash
                              width: double.maxFinite,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: listaFiltrada.length,
                                itemBuilder: (_, i) {
                                  final item = listaFiltrada[i];
                                  try {
                                    final ivaRow = listaIvas.firstWhere(
                                      (e) => e['id'] == item['id_cantidad_iva'],
                                      orElse: () => {'valor': 0.0},
                                    );

                                    final producto = Producto(
                                      id: item['id'] as int,
                                      codigo: item['codigo'].toString(),
                                      descripcion: item['descripcion'].toString(),
                                      precio: (item['precio'] as num).toDouble(),
                                      cantidad: 1,
                                      descuento: 0.0,
                                      idCantidadIva: (item['id_cantidad_iva'] as int? ?? 0),
                                      porcentajeIva: (ivaRow['valor'] as num).toDouble(),
                                      descripcionAdicional: item['descripcion_adicional']?.toString() ?? '',
                                    );

                                    return Card(
                                      margin: EdgeInsets.symmetric(vertical: 6),
                                      elevation: 1,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: ListTile(
                                        title: Text(producto.descripcion, style: TextStyle(fontWeight: FontWeight.bold)),
                                        subtitle: Text('Precio: \$${producto.precio.toStringAsFixed(2)} - IVA: ${(producto.porcentajeIva * 100).toStringAsFixed(0)}%'),
                                        onTap: () {
                                          Navigator.of(context).pop();
                                          agregarProducto(producto);
                                        },
                                      ),
                                    );
                                  } catch (e) {
                                    return ListTile(
                                      title: Text('Producto inválido'),
                                      subtitle: Text('Error: $e'),
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              Divider(),
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: mostrarDesgloseFactura,
                      child: Text('Ver más'),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Total: \$${total.toStringAsFixed(2)}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: observacionesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Observaciones',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: guardarFactura,
                child: Text('Generar Factura'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF9600),
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
