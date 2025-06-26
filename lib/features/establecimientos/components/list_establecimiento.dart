import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:facturador_app/features/establecimientos/widgets/establ_list_widget.dart';
import 'package:facturador_app/features/establecimientos/widgets/search_establecimiento.dart';
import 'package:facturador_app/features/establecimientos/widgets/toggle_establecimiento.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ListEstablecimientosComponents extends StatelessWidget {
  const ListEstablecimientosComponents({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<EstablecimientosBloc, EstablecimientosState>(
        listener: (context, state) {
          if (state is EstablecimientosAccionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state is EstablecimientosAccionFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        child: Column(
          children: [
            const SearchBarEstablecimiento(),
            const FilterToggleEstablecimiento(),
            Expanded(child: const EstablecimientoListWidget()),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: CustomButtonWidget(
                onPressed: () async {
                  final bool? result = await context.push<bool>(
                    '/establecimiento/edit',
                    extra: null,
                  );
                  if (result ?? false) {
                    context.read<EstablecimientosBloc>().add(
                      CargarEstablecimientos(),
                    );
                  }
                },
                title: 'Agregar Establecimiento',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
