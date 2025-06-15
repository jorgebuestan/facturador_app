import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/helpers/selection_bottom_sheet.dart';
import 'package:facturador_app/features/facturas/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetalleProductosFacturaComponent extends StatelessWidget {
  const DetalleProductosFacturaComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomContainerWidget(
      titleContainer: 'Detalle Factura',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () async {
                  final bloc = context.read<FacturaBloc>();
                  final productoSeleccionado =
                      await showSelectOptionBottomSheet<ProductosModel>(
                        context,
                        title: 'Seleccionar Producto',
                        items: bloc.state.productos,
                        titleToString: (producto) => producto.descripcion,
                        subTitleToString:
                            (producto) => producto.precio.toString(),
                      );

                  if (productoSeleccionado != null) {
                    bloc.add(AgregarProducto(producto: productoSeleccionado));
                  }
                },
                child: Text(
                  'Agregar Producto',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
          Divider(color: Colors.grey.shade400),
          BlocSelector<FacturaBloc, FacturaState, List<DetalleFacturaItems>>(
            selector: (state) => state.detalleFacturaItems,
            builder: (context, items) {
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    'No hay productos agregados',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return DetalleProductoFacturaWidget(item: item);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class DetalleProductoFacturaWidget extends StatelessWidget {
  final DetalleFacturaItems item;

  const DetalleProductoFacturaWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nombre del producto (flexible para que no se desborde)
          Expanded(
            flex: 3, // Damos más espacio al nombre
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
          Row(
            children: [
              // Botón de restar
              _buildIconButton(
                context: context,
                icon: Icons.remove,
                onPressed: () {
                  // Si la cantidad es 1, eliminar. Si no, restar.
                  if (item.cantidad <= 1) {
                    context.read<FacturaBloc>().add(
                      EliminarProducto(item.producto),
                    );
                  } else {
                    context.read<FacturaBloc>().add(DecrementarCantidad(item));
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Text(
                  item.cantidad.toString(), // Usamos la cantidad del item
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Botón de sumar
              _buildIconButton(
                context: context,
                icon: Icons.add,
                onPressed: () {
                  context.read<FacturaBloc>().add(IncrementarCantidad(item));
                },
              ),
            ],
          ),
          const SizedBox(width: 8),

          // --- Subtotal y Botón de Eliminar ---
          Expanded(
            flex: 2, // Damos espacio al subtotal
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '\$${item.subtotal.toStringAsFixed(2)}', // Usamos el subtotal calculado del item
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
