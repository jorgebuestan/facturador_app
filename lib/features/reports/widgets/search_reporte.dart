import 'package:facturador_app/features/reports/bloc/factura_list_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchBarReportesFactura extends StatelessWidget {
  const SearchBarReportesFactura({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Buscar Factura',
          border: OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (query) {
          context.read<FacturaListBloc>().add(BuscarFacturasReportes(query));
        },
      ),
    );
  }
}
