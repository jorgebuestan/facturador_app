import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductCardWidget extends StatelessWidget {
  final ProductosModel producto;
  const ProductCardWidget({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final bool isActivo = producto.estado == 1;
    final tipoProducto = producto.idTipoProducto == 1 ? 'SERVICIO' : 'BIENES';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tipoProducto,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Precio: \$${producto.precio.toStringAsFixed(2)} '),
            const SizedBox(height: 8),
            Text('Descripción: ${producto.descripcion}'),
            _ItemButtonProducto(isActivo: isActivo, codigo: producto.codigo),
          ],
        ),
      ),
    );
  }
}

class _ItemButtonProducto extends StatelessWidget {
  const _ItemButtonProducto({required this.isActivo, required this.codigo});

  final bool isActivo;
  final String codigo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Editar'),
            onPressed: () {
              /* Navegar a pantalla de edición pasando el `cliente` */
            },
          ),
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () {
              context.read<ProductosBloc>().add(
                ActualizarEstadoProducto(codigo: codigo, nuevoEstado: 0),
              );
            },
          )
        else
          TextButton.icon(
            icon: const Icon(Icons.restore, size: 16, color: Colors.green),
            label: const Text(
              'Restaurar',
              style: TextStyle(color: Colors.green),
            ),
            onPressed: () {
              context.read<ProductosBloc>().add(
                ActualizarEstadoProducto(codigo: codigo, nuevoEstado: 1),
              );
            },
          ),
      ],
    );
  }
}
