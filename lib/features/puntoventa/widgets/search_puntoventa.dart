import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchBarPuntoVenta extends StatelessWidget {
  const SearchBarPuntoVenta({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Buscar Puntos de Venta',
          border: OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (query) {
          context.read<PuntoVentaBloc>().add(BuscarPuntoVentaLocal(query));
        },
      ),
    );
  }
}
