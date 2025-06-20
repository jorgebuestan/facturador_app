import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/button_guardar_component.dart';
import 'package:facturador_app/features/facturas/components/detalle_producto.dart';
import 'package:facturador_app/features/facturas/components/info_cliente.dart';
import 'package:facturador_app/features/facturas/components/obsevacion_factura.dart';
import 'package:facturador_app/features/facturas/components/totales_factura.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
          context.pop(); // Volver atrás en caso de error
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
                // Detalles de la factura
                DetalleTotalesFactura(),
                SizedBox(height: 16),
                // Botón para guardar la factura
                ButtonGuardarFacturaComponent(),
              ],
            ),
          ),
        );
      },
    );
  }
}
