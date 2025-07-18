import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import '../widgets/cliente_modal.dart';
import '../widgets/editar_producto_modal.dart';
import 'listado_facturas.dart';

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
    });
  }

  Future<void> cargarFormasPago() async {
    final db = await DatabaseHelper.database;
    final result = await db.query('formas_pago');
    print("Formas de pago encontradas: $result"); // 👈 Agrega esto
    setState(() {
      formasPago = result;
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

      // Limpiar campos
      setState(() {
        productos.clear();
        clienteSeleccionado = null;
        formaPagoSeleccionadaId = null;
      });

      // Navegar a listado de facturas
      /*Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ListadoFacturasScreen()),
      );+*/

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
                decoration: InputDecoration(labelText: 'Forma de Pago'),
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
