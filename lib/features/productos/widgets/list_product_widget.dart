import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:facturador_app/features/productos/widgets/card_product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductListWidget extends StatelessWidget {
  const ProductListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductosBloc, ProductosState>(
      builder: (context, state) {
        if (state is ProductosLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ProductosLoaded) {
          if (state.filteredList.isEmpty) {
            return const Center(child: Text('No se encontraron productos.'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductosBloc>().add(
                CargarProductos(showEliminados: state.showEliminados),
              );
            },
            child: ListView.builder(
              itemCount: state.filteredList.length,
              itemBuilder: (context, index) {
                final producto = state.filteredList[index];
                return ProductCardWidget(producto: producto);
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
