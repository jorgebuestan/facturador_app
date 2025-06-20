import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:facturador_app/features/productos/bloc/productos_bloc.dart';
import 'package:facturador_app/features/productos/components/list_product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductosScreen extends StatelessWidget {
  const ProductosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => ProductosBloc(
            productosRepository: context.read<ProductosRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarProductos()),
      child: const ListProductsComponents(),
    );
  }
}
