import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
            const Divider(),
            Text(
              'Codigo del Establecimiento: ${establecimiento.numeroEstablecimiento.toString().padLeft(3, '0')} ',
            ),
            const SizedBox(height: 4),
            Text('Dirección: ${establecimiento.direccion}'),
            _ItemButtonEstablecimiento(
              isActivo: isActivo,
              codigo: establecimiento.numeroEstablecimiento,
              establecimiento: establecimiento,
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
    required this.establecimiento,
  });

  final bool isActivo;
  final int codigo;
  final EstablecimientoModel establecimiento;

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
                '/establecimiento/edit',
                extra: establecimiento,
              );
              if (result ?? false) {
                context.read<EstablecimientosBloc>().add(
                  CargarEstablecimientos(),
                );
              }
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
