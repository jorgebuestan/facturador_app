import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/editar_producto_factura.dart';
import 'package:facturador_app/features/facturas/helpers/selection_bottom_sheet.dart';
import 'package:facturador_app/features/facturas/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetalleProductosFacturaComponent extends StatelessWidget {
  const DetalleProductosFacturaComponent({super.key});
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
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Producto')),
                    DataColumn(label: Text('Cantidad')),
                    DataColumn(label: Text('Precio')),
                    DataColumn(label: Text('Total')),
                    DataColumn(label: Text('Accion')),
                  ],
                  rows:
                      items.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item.producto.descripcion)),
                            DataCell(Text(item.cantidad.toString())),
                            DataCell(Text(item.precioUnitario.toString())),
                            DataCell(Text(item.stotal.toString())),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {
                                      showEditProductBottomSheet(context, item);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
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
                        );
                      }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
