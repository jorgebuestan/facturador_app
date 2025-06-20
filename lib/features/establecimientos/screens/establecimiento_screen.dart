import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/repositories/establecimiento_repository.dart';
import 'package:facturador_app/features/establecimientos/bloc/establecimientos_bloc.dart';
import 'package:facturador_app/features/establecimientos/components/list_establecimiento.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EstablecimientoScreen extends StatelessWidget {
  const EstablecimientoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => EstablecimientosBloc(
            establecimientoRepository:
                context.read<EstablecimientoRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarEstablecimientos()),
      child: const ListEstablecimientosComponents(),
    );
  }
}
