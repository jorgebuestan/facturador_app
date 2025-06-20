import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:facturador_app/controller/repositories/formaPago_repository.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/components/factura_body.dart';
import 'package:facturador_app/features/facturas/helpers/confirmar_salida.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FactScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => FacturaBloc(
            clienteRepository: context.read<ClienteRepository>(),
            puntosventasRepository: context.read<PuntosVentasRepository>(),
            productosRepository: context.read<ProductosRepository>(),
            formasPagoRepository: context.read<FormasPagoRepository>(),
            facturaRepository: context.read<FacturaRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(CargaDatosFactura()),
      child: BlocListener<FacturaBloc, FacturaState>(
        listener: (context, state) {
          if (state.status == FacturaStatus.success) {
            context.pop(); // Volver atrás después de guardar la factura
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Éxito'),
                  content: const Text('Factura guardada exitosamente'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        context.pop();
                        context.pop();
                      },
                      child: const Text('Cerrar'),
                    ),
                  ],
                );
              },
            );
          } else if (state.status == FacturaStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.errorMessage}'),
                backgroundColor: Colors.red,
              ),
            );
            // context.pop(); // Volver atrás en caso de error
          } else if (state.status == FacturaStatus.validation) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Validación: ${state.errorMessage}'),
                backgroundColor: Colors.orange,
              ),
            );
          } else if (state.status == FacturaStatus.saving) {
            showDialog(
              context: context,
              barrierDismissible:
                  false, // No permitir cerrar el diálogo al tocar fuera
              builder: (BuildContext context) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.orange),
                );
              },
            );
          }
        },
        child: WillPopScope(
          onWillPop: () => confirmarSalida(context),
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Color(0xFF090452),
              title: Text('Facturación'),
              foregroundColor: Colors.white,
              centerTitle: true,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body: const FacturaBody(),
          ),
        ),
      ),
    );
  }
}
