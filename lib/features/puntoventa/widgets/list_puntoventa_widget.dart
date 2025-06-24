import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:facturador_app/features/puntoventa/widgets/card_puntoventa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PuntoVentaListWidget extends StatelessWidget {
  const PuntoVentaListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PuntoVentaBloc, PuntoVentaState>(
      builder: (context, state) {
        if (state is PuntoVentaLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is PuntoVentaLoaded) {
          if (state.filteredList.isEmpty) {
            return const Center(
              child: Text('No se encontraron puntos de ventas.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<PuntoVentaBloc>().add(
                CargarPuntoVenta(showEliminados: state.showEliminados),
              );
            },
            child: ListView.builder(
              itemCount: state.filteredList.length,
              itemBuilder: (context, index) {
                final puntoventa = state.filteredList[index];
                return PuntoVentaCardWidget(puntoventa: puntoventa);
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
