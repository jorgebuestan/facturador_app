import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetalleTotalesFactura extends StatefulWidget {
  const DetalleTotalesFactura({super.key});

  @override
  State<DetalleTotalesFactura> createState() => _DetalleTotalesFacturaState();
}

class _DetalleTotalesFacturaState extends State<DetalleTotalesFactura> {
  bool isVerDetalle = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FacturaBloc>().state;
    return Column(
      children: [
        Row(
          children: [
            Text(
              'TOTAL: \$${state.totalGeneral.toStringAsFixed(2)}',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                setState(() {
                  isVerDetalle = !isVerDetalle;
                });
              },
              child: Text(
                isVerDetalle ? 'Ocultar Detalle' : 'Ver Detalle',
                style: const TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
        const Divider(thickness: 2),
        if (isVerDetalle) ...[
          ...state.desgloseBaseImponible.entries.map((entry) {
            return Text(
              'Base Tarifa ${entry.key}: \$${entry.value.toStringAsFixed(2)}',
            );
          }),
          const Divider(),
          Text(
            'Subtotal sin Impuestos: \$${state.subtotalGeneral.toStringAsFixed(2)}',
          ),
          Text('Total Descuento: \$${state.totalDescuento.toStringAsFixed(2)}'),
          const Divider(),
          ...state.desgloseValorIva.entries.map((entry) {
            return Text(
              'Valor IVA ${entry.key}: \$${entry.value.toStringAsFixed(2)}',
            );
          }),
        ],
      ],
    );
  }
}
