import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import '../widgets/cliente_modal.dart';

class FacturaScreen extends StatefulWidget {
  @override
  _FacturaScreenState createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  Cliente? clienteSeleccionado;
  List<Producto> productos = [];

  String? establecimientoSeleccionado;
  String? puntoVentaSeleccionado;
  List<Map<String, dynamic>> establecimientos = [];
  List<Map<String, dynamic>> puntosDeVenta = [];

  @override
  void initState() {
    super.initState();
    cargarEstablecimientos();
  }

  Future<void> cargarEstablecimientos() async {
    final db = await DatabaseHelper.database;
    final est = await db.query('establecimientos');
    setState(() {
      establecimientos = est;
    });
  }

  Future<void> cargarPuntosVenta(String numeroEstablecimiento) async {
    final db = await DatabaseHelper.database;
    final numero = int.tryParse(numeroEstablecimiento);
    if (numero == null) return;

    final puntos = await db.query(
      'puntos_venta',
      where: 'numero_establecimiento = ?',
      whereArgs: [numero],
    );

    setState(() {
      puntosDeVenta = puntos;
      puntoVentaSeleccionado = null;
    });
  }

  void agregarProducto(Producto producto) {
    setState(() => productos.add(producto));
  }

  double get subtotal => productos.fold(0, (s, p) => s + p.precio * p.cantidad);
  double get iva => productos.fold(0, (s, p) => s + ((p.iva / 100) * p.precio * p.cantidad));
  double get total => subtotal + iva;

  void guardarFactura() {
    if (clienteSeleccionado == null ||
        productos.isEmpty ||
        establecimientoSeleccionado == null ||
        puntoVentaSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    final facturaData = {
      'establecimiento': establecimientoSeleccionado,
      'punto_venta': puntoVentaSeleccionado,
      'cliente': clienteSeleccionado!.toJson(),
      'productos': productos.map((p) => p.toJson()).toList(),
      'subtotal': subtotal,
      'iva': iva,
      'total': total,
      'fecha': DateTime.now().toIso8601String(),
    };

    print(facturaData);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Factura lista para procesar')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Facturación')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: establecimientoSeleccionado,
              decoration: InputDecoration(
                labelText: 'Establecimiento',
                border: OutlineInputBorder(),
              ),
              items: establecimientos.map((e) {
                return DropdownMenuItem(
                  value: e['numero_establecimiento'].toString(),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.7, // limitar ancho
                    child: Text(
                      e['nombre_comercial'] ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => establecimientoSeleccionado = value);
                if (value != null) cargarPuntosVenta(value);
              },
            ),
            SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: puntoVentaSeleccionado,
              decoration: InputDecoration(
                labelText: 'Punto de Venta',
                border: OutlineInputBorder(),
              ),
              items: puntosDeVenta.map((p) {
                return DropdownMenuItem(
                  value: p['numero_punto_venta'].toString(),
                  child: Text("Punto ${p['numero_punto_venta']} - ${p['nombre_comercial']}"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => puntoVentaSeleccionado = value);
              },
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
                child: Text(clienteSeleccionado?.nombre ?? 'Seleccionar cliente'),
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
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.descripcion, style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: p.cantidad.toString(),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(labelText: 'Cantidad'),
                                onChanged: (value) {
                                  final cantidad = double.tryParse(value) ?? 1;
                                  setState(() => productos[i].cantidad = cantidad);
                                },
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                initialValue: p.precio.toStringAsFixed(2),
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(labelText: 'Precio'),
                                onChanged: (value) {
                                  final precio = double.tryParse(value) ?? 0.0;
                                  setState(() => productos[i].precio = precio);
                                },
                              ),
                            ),
                            SizedBox(width: 12),
                            Column(
                              children: [
                                Text('IVA', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                Text('${p.iva}%', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            SizedBox(width: 12),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => productos.removeAt(i)),
                            ),
                          ],
                        ),
                      ],
                    ),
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

                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Selecciona un producto'), 
                    content: SizedBox(
                      width: double.maxFinite,
                      height: 400,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: data.length,
                        itemBuilder: (_, i) {
                          final item = data[i];
                          try {
                            final producto = Producto(
                              codigo: item['codigo'].toString(),
                              descripcion: item['descripcion'].toString(),
                              precio: (item['precio'] as num).toDouble(),
                              cantidad: 1,
                              iva: (item['iva'] != null ? item['iva'] as num : 0).toDouble(),
                            );

                            return Card(
                              margin: EdgeInsets.symmetric(vertical: 6),
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                title: Text(
                                  producto.descripcion,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Precio: \$${producto.precio.toStringAsFixed(2)} - IVA: ${producto.iva.toStringAsFixed(1)}%',
                                ),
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
                  ),
                );
              },
            ),

            Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal: \$${subtotal.toStringAsFixed(2)}'),
                Text('IVA: \$${iva.toStringAsFixed(2)}'),
                Text('Total: \$${total.toStringAsFixed(2)}'),
              ],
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
    );
  }
}
