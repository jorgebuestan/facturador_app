import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../config.dart';
import '../helpers/DatabaseHelper.dart';
import '../models/producto.dart';
import '../widgets/editar_producto_modal.dart';
import 'package:sqflite/sqflite.dart'; 
import 'package:intl/intl.dart';
import '../screens/listado_notascredito.dart';

class NotaCreditoScreen extends StatefulWidget {
  @override
  _NotaCreditoScreenState createState() => _NotaCreditoScreenState();
}

class _NotaCreditoScreenState extends State<NotaCreditoScreen> {
  List<Map<String, dynamic>> puntosCredito = [];
  int? puntoSeleccionadoId;
  Map<String, dynamic>? facturaSeleccionada;
  List<Producto> productosNota = [];
  List<Map<String, dynamic>> listaIvas = [];
  List<Map<String, dynamic>> formasPago = [];
  int? formaPagoSeleccionadaId;
  TextEditingController motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarListasIniciales();
  }

  Future<void> _cargarListasIniciales() async {
    final db = await DatabaseHelper.database;
    final puntos = await db.query('puntos_venta', where: 'id_tipo_comprobante = ?', whereArgs: [3]);
    final ivas = await db.query('cantidad_iva');
    final fp = await db.query('formas_pago');
    setState(() {
      puntosCredito = puntos;
      if (puntosCredito.isNotEmpty) puntoSeleccionadoId = puntosCredito.first['id'];
      listaIvas = ivas;
      formasPago = fp;
      if (formasPago.isNotEmpty) formaPagoSeleccionadaId = formasPago.first['id'];
    });
  }

  Future<void> _mostrarSelectorFacturas() async {
    final db = await DatabaseHelper.database;
    List<Map<String, dynamic>> facturas = await db.rawQuery('''
      SELECT f.*, 
        CASE 
          WHEN c.id_tipo_documento = 2 THEN c.razon_social 
          ELSE (c.nombres || ' ' || c.apellidos) 
        END AS nombre_cliente
      FROM facturas f
      LEFT JOIN clientes c ON c.id = f.id_cliente
      LEFT JOIN notas_credito nc ON nc.id_factura = f.id
      WHERE nc.id IS NULL
        AND c.documento != '9999999999999'
      ORDER BY f.fecha_factura DESC
    ''');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        TextEditingController searchController = TextEditingController();
        List<Map<String, dynamic>> filtered = [...facturas];

        return StatefulBuilder(
          builder: (context, setModalState) => Padding(
            padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(labelText: 'Buscar por cliente o número de factura'),
                  onChanged: (value) {
                    setModalState(() {
                      filtered = facturas.where((f) {
                        final nombre = f['nombre_cliente']?.toString().toLowerCase() ?? '';
                        final secuencia = f['secuencia']?.toString().padLeft(9, '0') ?? '';
                        final numCompleto = '${f['numero_establecimiento']}-${f['numero_punto_venta']}-$secuencia';
                        return nombre.contains(value.toLowerCase()) || numCompleto.contains(value);
                      }).toList();
                    });
                  },
                ),
                SizedBox(height: 10),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final f = filtered[i];
                      final secuencia = f['secuencia'].toString().padLeft(9, '0');
                      final numero = '${f['numero_establecimiento']}-${f['numero_punto_venta']}-$secuencia';
                      return ListTile(
                        title: Text(f['nombre_cliente'] ?? 'Sin nombre'),
                        subtitle: Text('N° $numero\n\$${f['total_cobrar']} - ${f['fecha_factura']}'),
                        onTap: () async {
                          setState(() => facturaSeleccionada = f);
                          Navigator.pop(context);
                          await _obtenerDetalleFactura(f['id']);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _obtenerDetalleFactura(int idFactura) async {
    try {
      print('🔄 Obteniendo detalle para factura ID: $idFactura');
      final db = await DatabaseHelper.database;
    final detalleLocal = await db.query(
      'facturas_detalle',
      where: 'id_factura = ?',
      whereArgs: [idFactura],
    );
    final factura = await db.query('facturas', where: 'id = ?', whereArgs: [idFactura], limit: 1); 
      final authData = await db.query('auth', limit: 1);
      final ruc = authData.first['ruc'];
      final token = authData.first['token'];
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

      print('🔁 Respuesta detalle: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['CodigoError'] == 200) {
          List itemsDetalle = data['0'] ?? [];
          List<Producto> productosCargados = itemsDetalle.map<Producto>((item) {
            int idProd = item['id_producto'] ?? 0;
            String codigo = item['codigo_producto'] ?? 'Producto';
            String descripcion = item['descripcion_producto'] ?? 'Producto';
            double cantidad = (item['cantidad_producto'] ?? 0).toDouble();
            double precio = (item['precio_individual'] ?? 0).toDouble();
            double descuento = (item['descuento'] ?? 0).toDouble();
            int idIva = item['id_cantidad_iva'] ?? 0;
            double porcentajeIva = 0.0;
            try {
              final ivaRow = listaIvas.firstWhere((iva) => iva['id'] == idIva); 
              porcentajeIva = getPorcentajeIVA(idIva);
            } catch (_) {}
            return Producto(
              id: idProd,
              codigo: codigo,
              descripcion: descripcion,
              cantidad: cantidad,
              precio: precio,
              descuento: descuento,
              idCantidadIva: idIva,
              porcentajeIva: porcentajeIva,
            );
          }).toList();

          setState(() {
            productosNota = productosCargados;
          });

          print('✅ Productos cargados: ${productosNota.length}');
        }
      }
    } catch (e) {
      print('❌ Error al obtener detalle: $e');
    }
  }

  double get _subtotal => productosNota.fold(0.0, (s, p) => s + p.subtotal);
  double get _totalDescuento => productosNota.fold(0.0, (s, p) => s + p.descuento);
  //double get _totalIva => productosNota.fold(0.0, (s, p) => s + p.valorIva);
  double get _totalIva => productosNota.fold(0.0, (s, p) {
    final base = (p.cantidad * p.precio) - p.descuento;
    final porcentaje = getPorcentajeIVA(p.idCantidadIva);
    final iva = (base * porcentaje * 100).floor() / 100;
    return s + iva;
  });
  double get _totalPagar => _subtotal - _totalDescuento + _totalIva;

  void _editarProducto(int index) async {
    Producto? editado = await mostrarEditarProductoModal(context, productosNota[index], listaIvas);
    if (editado != null) {
      setState(() {
        productosNota[index] = editado;
      });
    }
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

   Future<void> _generarNotaCredito() async {
  if (productosNota.isEmpty || facturaSeleccionada == null || motivoController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Complete todos los datos.')));
    return;
  }

  final db = await DatabaseHelper.database;
  final authData = await db.query('auth', limit: 1);
  final ruc = authData.first['ruc'];
  final token = authData.first['token'];

  final clienteId = facturaSeleccionada!['id_cliente'];
  final clienteData = await db.query(
    'clientes',
    where: 'id = ?',
    whereArgs: [clienteId],
    limit: 1,
  );

  final documentoCliente = clienteData.isNotEmpty ? clienteData.first['documento'] : '';
  final punto = puntosCredito.firstWhere((p) => p['id'] == puntoSeleccionadoId);

  final dataEnviar = {
    "ruc": ruc,
    "id_factura": facturaSeleccionada!['id'],
    "documento_cliente": documentoCliente,
    "numero_establecimiento": punto['numero_establecimiento'].toString().padLeft(3, '0'),
    "numero_punto_venta": punto['numero_punto_venta'].toString().padLeft(3, '0'),
    "fecha_emision": DateFormat('yyyy-MM-dd').format(DateTime.now()),
    "id_forma_pago": formaPagoSeleccionadaId,
    "motivo": motivoController.text.trim(),
    "productos": jsonEncode(productosNota.map((p) => p.toJsonApi()).toList()),
  };

  try {
    print('📤 Enviando nota de crédito: $dataEnviar');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Enviando Nota de Crédito al SRI.')),
    );
    final url = Uri.parse("${AppConfig.baseUrl}/api/movil/CrearNotaCredito");

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(dataEnviar),
    );

    print('🧾 CrearNotaCredito Respuesta: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['CodigoError'] == 200) {
        final nota = data['message'];

        if (nota == null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: No se recibió información de la nota.')));
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Firmando Nota de Crédito.')),
        );
        // Paso 1: Firmar
        final respFirmar = await http.post(
          Uri.parse("${AppConfig.baseUrl}/api/movil/ProcesarNotaCredito"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token'
          },
          body: jsonEncode({
            "ruc": ruc,
            "numero_establecimiento": nota['numero_establecimiento'],
            "numero_punto_venta": nota['numero_punto_venta'],
            "numero_secuencial": nota['secuencia'],
            "accion": 1,
          }),
        );

        print('📨 Firma: ${respFirmar.body}');

        if (respFirmar.statusCode == 200) {
          final dataFirma = jsonDecode(respFirmar.body);

          if (dataFirma['CodigoError'] == 200) {
            // Paso 2: Enviar al SRI
            final respSri = await http.post(
              Uri.parse("${AppConfig.baseUrl}/api/movil/ProcesarNotaCredito"),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token'
              },
              body: jsonEncode({
                "ruc": ruc,
                "numero_establecimiento": nota['numero_establecimiento'],
                "numero_punto_venta": nota['numero_punto_venta'],
                "numero_secuencial": nota['secuencia'],
                "accion": 2,
              }),
            );

            print('📨 Envío SRI: ${respSri.body}');

            nota['fecha_nota_credito'] = DateFormat('yyyy-MM-dd').format(DateTime.now());
            await guardarNotaLocal(db, nota, firmado: true, estado: 2, respuestaSri: respSri.body);
 
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('✅ Nota de crédito enviada al SRI.')),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => ListadoNotasCreditoScreen()),
            );
            return;
          } else {
            nota['fecha_nota_credito'] = DateFormat('yyyy-MM-dd').format(DateTime.now());
            await guardarNotaLocal(db, nota, firmado: false, estado: 1, respuestaSri: respFirmar.body);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('⚠️ Fallo firma. Guardada localmente.')),
            );
            return;
          }
        } else {
          nota['fecha_nota_credito'] = DateFormat('yyyy-MM-dd').format(DateTime.now());
          await guardarNotaLocal(db, nota, firmado: false, estado: 1, respuestaSri: respFirmar.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('⚠️ Error al firmar. Guardada localmente.')),
          );
          return;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error al crear: ${data['MensajeError']}')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error HTTP ${response.statusCode}')));
    }
  } catch (e) {
    print('❌ Error total: $e');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error inesperado.')));
  }
}

Future<void> guardarNotaLocal(Database db, Map nota,
    {required bool firmado, required int estado, required String respuestaSri}) async {
  await db.insert('notas_credito', {
    'id': nota['id'],
    'id_usuario': nota['id_usuario'],
    'id_tipo_comprobante': nota['id_tipo_comprobante'],
    'id_factura': nota['id_factura'],
    'numero_establecimiento': nota['numero_establecimiento'],
    'numero_punto_venta': nota['numero_punto_venta'],
    'secuencia': nota['secuencia'],
    'id_cliente': nota['id_cliente'],
    'id_tipo_venta': nota['id_tipo_venta'],
    'id_forma_pago': nota['id_forma_pago'],
    'subtotal': nota['subtotal'],
    'descuento': nota['descuento'],
    'total_iva': nota['total_iva'],
    'total_ice': nota['total_ice'],
    'total_cobrar': nota['total_cobrar'],
    'firmado': firmado ? 1 : 0,
    'respuesta_sri': respuestaSri,
    'id_estado_documento': estado,
    'autorizacion': nota['autorizacion'],
    'fecha_nota_credito': nota['fecha_nota_credito'],
    'motivo': nota['motivo'],
    'created_at': nota['created_at'],
    'updated_at': nota['updated_at'],
  },
  conflictAlgorithm: ConflictAlgorithm.replace, // evita duplicados
  );
}

  @override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async {
      final shouldExit = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Confirmar salida'),
          content: Text('¿Está seguro que desea salir sin guardar la nota de crédito?'),
          actions: [
            TextButton(
              child: Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text('Salir'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
      return shouldExit ?? false;
    },
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF090452),
        title: Text('Nueva Nota de Crédito'),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<int>(
                value: puntoSeleccionadoId,
                decoration: InputDecoration(labelText: 'Punto de Emisión', border: OutlineInputBorder()),
                items: puntosCredito.map((p) {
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
            ElevatedButton.icon(
              onPressed: _mostrarSelectorFacturas,
              icon: Icon(Icons.search),
              label: Text('Seleccionar Factura'),
            ),
            if (facturaSeleccionada != null) ...[
              SizedBox(height: 12),
              Text('Factura: ${facturaSeleccionada!['nombre_cliente']}'),
              Text('Fecha: ${facturaSeleccionada!['fecha_factura']}'),
              SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: productosNota.length,
                  itemBuilder: (_, i) {
                    final p = productosNota[i];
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
                          onPressed: () => setState(() => productosNota.removeAt(i)),
                        ),
                        onTap: () async {
                          final actualizado = await mostrarEditarProductoModal(context, p, listaIvas, esNotaCredito: true);
                          if (actualizado != null) {
                            setState(() => productosNota[i] = actualizado);
                          }
                        },
                      ),
                    );
                  },
                ),
              ), 
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Subtotal: \$${_subtotal.toStringAsFixed(2)}'),
                    Text('Descuento: \$${_totalDescuento.toStringAsFixed(2)}'),
                    Text('IVA: \$${_totalIva.toStringAsFixed(2)}'),
                    Text('Total a devolver: \$${_totalPagar.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              TextField(
                controller: motivoController,
                decoration: InputDecoration(labelText: 'Motivo de la nota de crédito'),
                maxLines: 3,
              ),
              SizedBox(height: 12),
              Center(
                child: ElevatedButton.icon(
                  icon: Icon(Icons.receipt_long),
                  label: Text('Generar Nota de Crédito'),
                  onPressed: _generarNotaCredito,
                ),
              ),
            ]
          ],
        ),
      ),
    ),
  );
}
}
