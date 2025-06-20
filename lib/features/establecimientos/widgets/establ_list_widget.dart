import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:facturador_app/features/establecimientos/widgets/card_establecimiento.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EstablecimientoListWidget extends StatelessWidget {
  const EstablecimientoListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EstablecimientosBloc, EstablecimientosState>(
      builder: (context, state) {
        if (state is EstablecimientosLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is EstablecimientosLoaded) {
          if (state.filteredList.isEmpty) {
            return const Center(child: Text('No se encontraron clientes.'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<EstablecimientosBloc>().add(
                CargarEstablecimientos(showEliminados: state.showEliminados),
              );
            },
            child: ListView.builder(
              itemCount: state.filteredList.length,
              itemBuilder: (context, index) {
                final establecimiento = state.filteredList[index];
                return EstablecimientoCardWidget(
                  establecimiento: establecimiento,
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
