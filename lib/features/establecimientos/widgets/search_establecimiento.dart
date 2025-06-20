import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchBarEstablecimiento extends StatelessWidget {
  const SearchBarEstablecimiento({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Buscar Establecimiento',
          border: OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (query) {
          context.read<EstablecimientosBloc>().add(
            BuscarEstablecimientosLocal(query),
          );
        },
      ),
    );
  }
}
