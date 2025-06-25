import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/editar_producto_factura.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetalleProductoFacturaWidget extends StatelessWidget {
  final DetalleFacturaItems item;

  const DetalleProductoFacturaWidget({required this.item});

  void showEditProductBottomSheet(
    BuildContext context,
    DetalleFacturaItems item,
  ) {
    showModalBottomSheet(
      context: context,
      // Esto es clave para que el sheet se ajuste al teclado y no se oculte el contenido.
      isScrollControlled: true,
      // Para darle bordes redondeados
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (_) {
        // Pasamos el BLoC al contexto del BottomSheet
        return BlocProvider.value(
          value: context.read<FacturaBloc>(),
          // Usamos SingleChildScrollView por si el contenido es más grande que la pantalla
          child: SingleChildScrollView(
            child: EditarProductoFacturaComponent(item: item),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showEditProductBottomSheet(context, item);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            // Nombre del producto (flexible para que no se desborde)
            Expanded(
              flex: 4, // Damos más espacio al nombre
              child: Text(
                item
                    .producto
                    .descripcion, // Usamos el nombre del producto del item
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),

            // --- Control de Cantidad ---
            // Expanded(
            //   flex: 4,
            //   child: Row(
            //     children: [
            //       // Botón de restar
            //       _buildIconButton(
            //         context: context,
            //         icon: Icons.remove,
            //         onPressed: () {
            //           // Si la cantidad es 1, eliminar. Si no, restar.
            //           if (item.cantidad <= 1) {
            //             context.read<FacturaBloc>().add(
            //               EliminarProducto(item.producto),
            //             );
            //           } else {
            //             context.read<FacturaBloc>().add(
            //               DecrementarCantidad(item),
            //             );
            //           }
            //         },
            //       ),
            //       Padding(
            //         padding: const EdgeInsets.symmetric(horizontal: 12.0),
            //         child: Text(
            //           item.cantidad.toString(), // Usamos la cantidad del item
            //           style: const TextStyle(
            //             fontSize: 16,
            //             fontWeight: FontWeight.bold,
            //           ),
            //         ),
            //       ),
            //       // Botón de sumar
            //       _buildIconButton(
            //         context: context,
            //         icon: Icons.add,
            //         onPressed: () {
            //           context.read<FacturaBloc>().add(
            //             IncrementarCantidad(item),
            //           );
            //         },
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(width: 8),

            // --- Subtotal y Botón de Eliminar ---
            Expanded(
              flex: 6, // Damos espacio al subtotal
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      item.cantidad.toStringAsFixed(
                        2,
                      ), // Usamos el subtotal calculado del item
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '\$${item.precioUnitario.toStringAsFixed(2)}', // Usamos el subtotal calculado del item
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '\$${item.subtotal.toStringAsFixed(2)}', // Usamos el subtotal calculado del item
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Botón para eliminar directamente la fila
                  _buildIconButton(
                    context: context,
                    icon: Icons.delete_outline,
                    color: Colors.red,
                    onPressed: () {
                      context.read<FacturaBloc>().add(
                        EliminarProducto(item.producto),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper para crear los botones y no repetir código
  Widget _buildIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Icon(
          icon,
          color: color ?? Theme.of(context).primaryColor,
          size: 20,
        ),
      ),
    );
  }
}
