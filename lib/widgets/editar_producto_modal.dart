import 'package:flutter/material.dart';
import '../models/producto.dart';
import 'package:flutter/services.dart';

Future<Producto?> mostrarEditarProductoModal(
  BuildContext context,
  Producto producto,
  List<Map<String, dynamic>> listaIvas, {
  bool esNotaCredito = false,
}) async {
  final cantidadController = TextEditingController(
    text: producto.cantidad.toStringAsFixed(4),
  );
  final precioController = TextEditingController(
    text: producto.precio.toStringAsFixed(4),
  );
  final descuentoController = TextEditingController(
    text: producto.descuento.toStringAsFixed(2),
  );
  final descripcionAdicionalController = TextEditingController(
    text: producto.descripcionAdicional ?? '',
  );

  int idIvaSeleccionado = producto.idCantidadIva;

  final idsDisponibles = listaIvas.map((e) => e['id']).toList();
  if (!idsDisponibles.contains(idIvaSeleccionado)) {
    idIvaSeleccionado = idsDisponibles.first;
  }

  double obtenerPorcentajeIva(int id) {
    final iva = listaIvas.firstWhere((e) => e['id'] == id);
    return (iva['porcentaje'] ?? iva['valor'] ?? 0) * 1.0;
  }

  return showDialog<Producto>(
    context: context,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          final cantidad = double.tryParse(cantidadController.text) ?? producto.cantidad;
          final precio = double.tryParse(precioController.text) ?? producto.precio;
          final descuento = double.tryParse(descuentoController.text) ?? 0.0;
          final iva = obtenerPorcentajeIva(idIvaSeleccionado);

          final totalReal = ((cantidad * precio - descuento) * (1 + iva));
          final totalRedondeado = double.parse(totalReal.toStringAsFixed(2));

          return AlertDialog(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  esNotaCredito ? 'Editar producto (nota de crédito)' : 'Editar Producto',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(producto.descripcion, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: cantidadController,
                    decoration: InputDecoration(labelText: 'Cantidad'),
                    keyboardType: TextInputType.numberWithOptions(decimal: true), 
                    inputFormatters: [DecimalPointInputFormatter()],
                    onChanged: (_) => setState(() {}),
                  ),
                  TextField(
                    controller: precioController,
                    decoration: InputDecoration(labelText: 'Precio'),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [DecimalPointInputFormatter()],
                    onChanged: (_) => setState(() {}),
                  ),
                  TextField(
                    controller: descuentoController,
                    decoration: InputDecoration(labelText: 'Descuento'),
                    enabled: !esNotaCredito,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [DecimalPointInputFormatter()],
                    onChanged: (_) => setState(() {}),
                  ),
                  TextField(
                    controller: descripcionAdicionalController,
                    decoration: InputDecoration(labelText: 'Descripción adicional'),
                    enabled: !esNotaCredito,
                  ),
                  DropdownButtonFormField<int>(
                    value: idIvaSeleccionado,
                    items: listaIvas.map((iva) {
                      return DropdownMenuItem<int>(
                        value: iva['id'] as int,
                        child: Text(iva['descripcion']),
                      );
                    }).toList(),
                    onChanged: !esNotaCredito
                        ? (value) => setState(() => idIvaSeleccionado = value!)
                        : null,
                    decoration: InputDecoration(labelText: 'IVA'),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Total: \$${totalReal.toStringAsFixed(4)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: (esNotaCredito && totalRedondeado > producto.totalConIva)
                          ? Colors.red
                          : Colors.black,
                    ),
                  ),
                  if (esNotaCredito && totalRedondeado > producto.totalConIva)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'El total no puede ser mayor al original (\$${producto.totalConIva.toStringAsFixed(2)})',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final nuevaCantidad = double.tryParse(cantidadController.text) ?? producto.cantidad;
                  final nuevoPrecio = double.tryParse(precioController.text) ?? producto.precio;
                  final nuevoDescuento = double.tryParse(descuentoController.text) ?? producto.descuento;
                  final nuevoIva = obtenerPorcentajeIva(idIvaSeleccionado);

                  final nuevoTotalReal = ((nuevoPrecio * nuevaCantidad - nuevoDescuento) * (1 + nuevoIva));
                  final nuevoTotal = double.parse(nuevoTotalReal.toStringAsFixed(2));

                  if (esNotaCredito && nuevoTotal > producto.totalConIva) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('❌ El total no puede ser mayor al valor original.')),
                    );
                    return;
                  }

                  final nuevaDescripcionAdicional = descripcionAdicionalController.text;

                  Navigator.pop(
                    context,
                    producto.copyWith(
                      cantidad: nuevaCantidad,
                      precio: nuevoPrecio,
                      descuento: nuevoDescuento,
                      idCantidadIva: idIvaSeleccionado,
                      porcentajeIva: nuevoIva,
                      descripcionAdicional: nuevaDescripcionAdicional,
                    ),
                  );
                },
                child: Text('Guardar'),
              ),
            ],
          );
        },
      );
    },
  );
}

class DecimalPointInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(',', '.');

    if (text.isEmpty) return newValue;
    if (text.startsWith('.')) return oldValue;
    if ('.'.allMatches(text).length > 1) return oldValue;

    final regex = RegExp(r'^\d+(\.\d{0,4})?$'); // ← permite hasta 4 decimales
    if (!regex.hasMatch(text)) return oldValue;

    return TextEditingValue(
      text: text,
      selection: newValue.selection,
    );
  }
}
