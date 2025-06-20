import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/features/clientes/bloc/clientes_bloc.dart';
import 'package:facturador_app/features/clientes/components/client_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClienteListScreen extends StatelessWidget {
  const ClienteListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => ClientesBloc(
            clienteRepository: context.read<ClienteRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(const CargarClientes()),
      child: const ClientListView(),
    );
  }
}
