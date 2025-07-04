
import 'package:flutter/material.dart';
import '../models/producto.dart';
import 'package:flutter/services.dart';

Future<Producto?> mostrarEditarProductoModal(
  BuildContext context,
  Producto producto,
  List<Map<String, dynamic>> listaIvas,
) async {
  final cantidadController = TextEditingController(
    text: producto.cantidad.toInt().toString(),
  );
  final precioController = TextEditingController(text: producto.precio.toStringAsFixed(2));
  final descuentoController = TextEditingController(text: producto.descuento.toStringAsFixed(2)); 
  int idIvaSeleccionado = producto.idCantidadIva;
  final descripcionAdicionalController = TextEditingController(
    text: producto.descripcionAdicional ?? '',
  );

  final idsDisponibles = listaIvas.map((e) => e['id']).toList();
  if (!idsDisponibles.contains(idIvaSeleccionado)) {
    idIvaSeleccionado = idsDisponibles.first;
  }

  double obtenerPorcentajeIva(int id) {
    return listaIvas.firstWhere((e) => e['id'] == id)['valor'] * 1.0;
  }

  return showDialog<Producto>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Editar Producto', style: TextStyle(fontWeight: FontWeight.bold)),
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
                keyboardType: TextInputType.number,
                inputFormatters: [ 
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,]+')),
                  DecimalPointInputFormatter(),
                ],
              ),
              TextField(
                controller: precioController,
                decoration: InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,]+')),
                  DecimalPointInputFormatter(),
                ],
              ),
              TextField(
                controller: descuentoController,
                decoration: InputDecoration(labelText: 'Descuento'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,]+')),
                  DecimalPointInputFormatter(),
                ],
              ),
              TextField(
                controller: descripcionAdicionalController,
                decoration: InputDecoration(labelText: 'Descripción adicional'),
                keyboardType: TextInputType.text,
              ),
              DropdownButtonFormField<int>(
                value: idIvaSeleccionado,
                items: listaIvas.map((iva) {
                  return DropdownMenuItem<int>(
                    value: iva['id'] as int,
                    child: Text(iva['descripcion']),
                  );
                }).toList(),
                onChanged: null, // ← Desactiva la edición
                decoration: InputDecoration(labelText: 'IVA'),
              ),
              SizedBox(height: 12),
              Text(
                'Total: \$${(((double.tryParse(precioController.text) ?? 0.0) * (double.tryParse(cantidadController.text) ?? 1) - (double.tryParse(descuentoController.text) ?? 0.0)) * (1 + obtenerPorcentajeIva(idIvaSeleccionado))).toStringAsFixed(4)}',
                style: TextStyle(fontWeight: FontWeight.bold),
              )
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
              final nuevoDescuento = double.tryParse(descuentoController.text) ?? 0.0;
              final nuevoIva = obtenerPorcentajeIva(idIvaSeleccionado);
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
}


class DecimalPointInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(',', '.');

    // Permitir vacío (para que se pueda borrar)
    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // No permitir que empiece con punto
    if (text.startsWith('.')) return oldValue;

    // No permitir más de un punto decimal
    if ('.'.allMatches(text).length > 1) return oldValue;

    // Validar número con hasta 2 decimales
    final regex = RegExp(r'^\d+(\.\d{0,2})?$');
    if (!regex.hasMatch(text)) return oldValue;

    // Retornar el nuevo valor con el texto corregido
    return TextEditingValue(
      text: text,
      selection: newValue.selection,
    );
  }
}