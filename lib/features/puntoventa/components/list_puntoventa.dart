import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:facturador_app/features/puntoventa/widgets/list_puntoventa_widget.dart';
import 'package:facturador_app/features/puntoventa/widgets/search_puntoventa.dart';
import 'package:facturador_app/features/puntoventa/widgets/toggle_puntoventa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ListPuntoVentaComponents extends StatelessWidget {
  const ListPuntoVentaComponents({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<PuntoVentaBloc, PuntoVentaState>(
        listener: (context, state) {
          if (state is PuntoVentaAccionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state is PuntoVentaAccionFailure) {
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
            const SearchBarPuntoVenta(),
            const FilterTogglePuntoVenta(),
            Expanded(child: const PuntoVentaListWidget()),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: CustomButtonWidget(
                onPressed: () async {
                  final bool? result = await context.push<bool>(
                    '/puntoventa/edit',
                    extra: null,
                  );
                  if (result ?? false) {
                    context.read<PuntoVentaBloc>().add(
                      const CargarPuntoVenta(),
                    );
                  }
                },
                title: 'Agregar Punto de Venta',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
