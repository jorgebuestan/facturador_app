import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FilterToggleProduct extends StatelessWidget {
  const FilterToggleProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProductosBloc, ProductosState, int>(
      selector:
          (state) => (state is ProductosLoaded) ? state.showEliminados : 0,
      builder: (context, showEliminados) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Mostrar productos eliminados'),
              Switch(
                value: showEliminados == 1,
                onChanged: (value) {
                  context.read<ProductosBloc>().add(
                    CargarProductos(showEliminados: value ? 1 : 0),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
