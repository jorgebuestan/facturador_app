import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:facturador_app/features/puntoventa/bloc/punto_venta_bloc.dart';
import 'package:facturador_app/features/puntoventa/components/list_puntoventa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PuntoventaScreen extends StatelessWidget {
  const PuntoventaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => PuntoVentaBloc(
            puntosVentasRepository: context.read<PuntosVentasRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarPuntoVenta()),
      child: const ListPuntoVentaComponents(),
    );
  }
}
