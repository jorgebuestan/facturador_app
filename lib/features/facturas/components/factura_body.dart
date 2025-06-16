import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/button_guardar_component.dart';
import 'package:facturador_app/features/facturas/components/detalle_producto.dart';
import 'package:facturador_app/features/facturas/components/info_cliente.dart';
import 'package:facturador_app/features/facturas/components/obsevacion_factura.dart';
import 'package:facturador_app/features/facturas/components/totales_factura.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FacturaBody extends StatelessWidget {
  const FacturaBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FacturaBloc, FacturaState>(
      builder: (context, state) {
        if (state.status == FacturaStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == FacturaStatus.error) {
          return Center(
            child: Text(
              state.errorMessage ?? 'Error al cargar los datos',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        InformacionClienteComponent(),
                        SizedBox(height: 16),
                        DetalleProductosFacturaComponent(),
                        SizedBox(height: 16),
                        AgregarObservacionFacturaComponent(),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // Otros componentes de la factura
                DetalleTotalesFactura(),
                SizedBox(height: 16),

                ButtonGuardarFacturaComponent(),
              ],
            ),
          ),
        );
      },
    );
  }
}
