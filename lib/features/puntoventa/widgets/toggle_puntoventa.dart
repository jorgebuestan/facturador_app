import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FilterTogglePuntoVenta extends StatelessWidget {
  const FilterTogglePuntoVenta({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PuntoVentaBloc, PuntoVentaState, int>(
      selector:
          (state) => (state is PuntoVentaLoaded) ? state.showEliminados : 0,
      builder: (context, showEliminados) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Mostrar Puntos de Venta eliminados'),
              Switch(
                value: showEliminados == 1,
                onChanged: (value) {
                  context.read<PuntoVentaBloc>().add(
                    CargarPuntoVenta(showEliminados: value ? 1 : 0),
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
