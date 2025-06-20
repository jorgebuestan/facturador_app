import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:facturador_app/features/facturas/Listar/bloc/factura_list_bloc.dart';
import 'package:facturador_app/features/facturas/Listar/widgets/card_factura.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FacturasListadoScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => FacturaListBloc(
            facturaRepository: context.read<FacturaRepository>(),
            clientesRepository: context.read<ClienteRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarFacturas()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF090452),
          title: Text('Facturación'),
          foregroundColor: Colors.white,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<FacturaListBloc, FacturaListState>(
                builder: (context, state) {
                  if (state is FacturaListLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is FacturaListLoaded) {
                    if (state.filteredList.isEmpty) {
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
                            title: (factura.cliente),
                            date: (factura.factura.fechaFactura.toString()),
                            total: (factura.factura.totalCobrar.toString()),
                            status: (factura.factura.idEstadoDocumento),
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
