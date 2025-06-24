import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchBarProduct extends StatelessWidget {
  const SearchBarProduct();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Buscar productos',
          border: OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (query) {
          context.read<ProductosBloc>().add(BuscarProductosLocal(query));
        },
      ),
    );
  }
}
