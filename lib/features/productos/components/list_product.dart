import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:facturador_app/features/productos/widgets/list_product_widget.dart';
import 'package:facturador_app/features/productos/widgets/search_product.dart';
import 'package:facturador_app/features/productos/widgets/toggle_product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/web.dart';

class ListProductsComponents extends StatelessWidget {
  const ListProductsComponents({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ProductosBloc, ProductosState>(
        listener: (context, state) {
          if (state is ProductosAccionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state is ProductosAccionFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        child: Column(
          children: [
            const SearchBarProduct(),
            const FilterToggleProduct(),
            Expanded(child: const ProductListWidget()),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: CustomButtonWidget(
                onPressed: () async {
                  final bool? result = await context.push<bool>(
                    '/products/edit',
                    extra: null,
                  );
                  Logger().d('Result from product edit: $result');
                  if (result ?? false) {
                    context.read<ProductosBloc>().add(CargarProductos());
                  }
                },
                title: 'Agregar Producto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
