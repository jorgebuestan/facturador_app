import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FilterToggleEstablecimiento extends StatelessWidget {
  const FilterToggleEstablecimiento({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<EstablecimientosBloc, EstablecimientosState, int>(
      selector:
          (state) =>
              (state is EstablecimientosLoaded) ? state.showEliminados : 0,
      builder: (context, showEliminados) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Mostrar Establecimientos eliminados'),
              Switch(
                value: showEliminados == 1,
                onChanged: (value) {
                  context.read<EstablecimientosBloc>().add(
                    CargarEstablecimientos(showEliminados: value ? 1 : 0),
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
