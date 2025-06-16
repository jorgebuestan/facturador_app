import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/editar_producto_factura.dart';
import 'package:facturador_app/features/facturas/helpers/selection_bottom_sheet.dart';
import 'package:facturador_app/features/facturas/widgets/custom_container.dart';
import 'package:facturador_app/features/facturas/widgets/item_details_factura.dart';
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
