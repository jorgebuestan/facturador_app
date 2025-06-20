import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EstablecimientoCardWidget extends StatelessWidget {
  final EstablecimientoModel establecimiento;
  const EstablecimientoCardWidget({super.key, required this.establecimiento});

  @override
  Widget build(BuildContext context) {
    final bool isActivo = establecimiento.estado == 1;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              establecimiento.nombreComercial,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Codigo del Establecimiento: \$${establecimiento.numeroEstablecimiento} ',
            ),
            const SizedBox(height: 8),
            Text('Dirección: ${establecimiento.direccion}'),
            _ItemButtonEstablecimiento(
              isActivo: isActivo,
              codigo: establecimiento.numeroEstablecimiento,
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
    required this.codigo,
  });

  final bool isActivo;
  final int codigo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Editar'),
            onPressed: () {
              /* Navegar a pantalla de edición pasando el `cliente` */
            },
          ),
        if (isActivo)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () {
              context.read<EstablecimientosBloc>().add(
                ActualizarEstadoEstablecimiento(
                  establecimiento: codigo,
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
              context.read<EstablecimientosBloc>().add(
                ActualizarEstadoEstablecimiento(
                  establecimiento: codigo,
                  nuevoEstado: 1,
                ),
              );
            },
          ),
      ],
    );
  }
}
