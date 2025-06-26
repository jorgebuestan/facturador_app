import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:facturador_app/features/reports/bloc/factura_list_bloc.dart';
import 'package:facturador_app/features/reports/widgets/card_factura.dart';
import 'package:facturador_app/features/reports/widgets/filter_factura_widget.dart';
import 'package:facturador_app/features/reports/widgets/search_reporte.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FacturasEmitidasScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => FacturaListBloc(
            facturaRepository: context.read<FacturaRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarFacturas()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF090452),
          title: Text('Facturas Emitidas'),
          foregroundColor: Colors.white,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Column(
          children: [
            const FilterFacturaWidget(isEmitidas: true),
            const SizedBox(height: 8.0),
            SearchBarReportesFactura(),
            const SizedBox(height: 8.0),
            Expanded(
              child: BlocBuilder<FacturaListBloc, FacturaListState>(
                builder: (context, state) {
                  if (state is FacturaListLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is FacturaListLoaded) {
                    if (state.facturas.isEmpty) {
                      return const Center(
                        child: Text('No hay facturas disponibles'),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<FacturaListBloc>().add(
                          const CargarFacturas(),
                        );
                      },
                      child: ListView.builder(
                        itemCount: state.filteredList.length,
                        itemBuilder: (context, index) {
                          final factura = state.filteredList[index];
                          return ItemFacturaCard(
                            factura: factura,
                            isEmitida: true,
                          );
                        },
                      ),
                    );
                  } else if (state is FacturaListAccionFailure) {
                    return Center(child: Text(state.error));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: CustomButtonWidget(
                onPressed: () {
                  context.push('/factura', extra: null);
                },
                title: 'Registrar Factura',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
