import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PuntoVentaCardWidget extends StatelessWidget {
  final PuntosVentasModel puntoventa;
  const PuntoVentaCardWidget({super.key, required this.puntoventa});

  @override
  Widget build(BuildContext context) {
    final tipoComprobante =
        [
          'FACTURA',
          'LÍQUIDACIÓN DE COMPRA',
          'NOTA DE CRÉDITO',
          'NOTA DE DÉBITO',
          'GUÍA DE REMISIÓN',
          'COMPROBANTE DE RETENCIÓN',
        ][(puntoventa.idTipoComprobante) - 1];
    final bool isActivo = puntoventa.estado == 1;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tipoComprobante,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Establecimiento: \$${puntoventa.numeroEstablecimiento.toString().padLeft(3, '0')} ',
            ),
            const SizedBox(height: 8),
            Text(
              'Punto de Venta: ${puntoventa.numeroPuntoVenta.toString().padLeft(3, '0')}',
            ),
            const SizedBox(height: 8),
            Text(
              'Secuencia: ${puntoventa.secuencia.toString().padLeft(8, '0')}',
            ),
            _ItemButtonEstablecimiento(
              isActivo: isActivo,
              puntoventa: puntoventa,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemButtonEstablecimiento extends StatelessWidget {
  const _ItemButtonEstablecimiento({
    required this.isActivo,
    required this.puntoventa,
  });

  final bool isActivo;
  final PuntosVentasModel puntoventa;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Editar'),
            onPressed: () async {
              final bool? result = await context.push<bool>(
                '/puntoventa/edit',
                extra: puntoventa,
              );
              if (result ?? false) {
                context.read<PuntoVentaBloc>().add(const CargarPuntoVenta());
              }
            },
          ),
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () {
              context.read<PuntoVentaBloc>().add(
                ActualizarEstadoPuntoVenta(
                  comprobante: puntoventa.idTipoComprobante,
                  establecimiento: puntoventa.numeroEstablecimiento,
                  puntoVenta: puntoventa.numeroPuntoVenta,
                  nuevoEstado: 0,
                ),
              );
            },
          )
        else
          TextButton.icon(
            icon: const Icon(Icons.restore, size: 16, color: Colors.green),
            label: const Text(
              'Restaurar',
              style: TextStyle(color: Colors.green),
            ),
            onPressed: () {
              context.read<PuntoVentaBloc>().add(
                ActualizarEstadoPuntoVenta(
                  comprobante: puntoventa.idTipoComprobante,
                  establecimiento: puntoventa.numeroEstablecimiento,
                  puntoVenta: puntoventa.numeroPuntoVenta,
                  nuevoEstado: 1,
                ),
              );
            },
          ),
      ],
    );
  }
}
