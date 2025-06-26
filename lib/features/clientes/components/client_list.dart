import 'package:facturador_app/app/shared/helpers/dialog_confirmar_eliminar.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/features/clientes/bloc/clientes_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ClientListView extends StatelessWidget {
  const ClientListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ClientesBloc, ClientesState>(
        listener: (context, state) {
          if (state is ClienteAccionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state is ClienteAccionFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        child: Column(
          children: [
            const _SearchBar(),
            const _FilterToggle(),
            Expanded(child: const _ClientList()),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: CustomButtonWidget(
                onPressed: () async {
                  final bool? result = await context.push<bool>(
                    '/clients/edit',
                    extra: null,
                  );
                  if (result ?? false) {
                    context.read<ClientesBloc>().add(
                      CargarClientes(showEliminados: 0),
                    );
                  }
                },
                title: 'Agregar Cliente',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Buscar cliente',
          border: OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (query) {
          context.read<ClientesBloc>().add(BuscarClientesLocal(query));
        },
      ),
    );
  }
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ClientesBloc, ClientesState, int>(
      selector: (state) => (state is ClienteLoaded) ? state.showEliminados : 0,
      builder: (context, showEliminados) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Mostrar clientes eliminados'),
              Switch(
                value: showEliminados == 1,
                onChanged: (value) {
                  context.read<ClientesBloc>().add(
                    CargarClientes(showEliminados: value ? 1 : 0),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClientList extends StatelessWidget {
  const _ClientList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientesBloc, ClientesState>(
      builder: (context, state) {
        if (state is ClientesLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ClienteLoaded) {
          if (state.filteredList.isEmpty) {
            return const Center(child: Text('No se encontraron clientes.'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ClientesBloc>().add(
                CargarClientes(showEliminados: state.showEliminados),
              );
            },
            child: ListView.builder(
              itemCount: state.filteredList.length,
              itemBuilder: (context, index) {
                return _ClientCard(cliente: state.filteredList[index]);
              },
            ),
          );
        }
        return const Center(child: Text('Cargando...'));
      },
    );
  }
}

class _ClientCard extends StatelessWidget {
  final ClienteModel cliente;
  const _ClientCard({required this.cliente});

  @override
  Widget build(BuildContext context) {
    final bool isActivo = cliente.estado == 1;
    final ruc = cliente.documento;
    final tipoDocumento =
        cliente.idTipoDocumento == 2
            ? 'RUC'
            : cliente.idTipoDocumento == 3
            ? 'Pasaporte'
            : 'Cédula';

    final nombre =
        cliente.idTipoDocumento == 2
            ? cliente.razonSocial ?? 'Sin razón social'
            : '${cliente.nombres ?? ''} ${cliente.apellidos ?? ''}'.trim();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombre, style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            Text('$tipoDocumento: $ruc'),
            Text(
              'Email: ${cliente.email != '' ? cliente.email : 'No disponible'}',
            ),
            Text(
              'Dirección: ${cliente.direccion != '' ? cliente.direccion : 'No disponible'}',
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isActivo)
                  TextButton.icon(
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Editar'),
                    onPressed: () async {
                      final bool? result = await context.push<bool>(
                        '/clients/edit',
                        extra: cliente,
                      );
                      if (result ?? false) {
                        context.read<ClientesBloc>().add(
                          CargarClientes(showEliminados: 0),
                        );
                      }
                    },
                  ),
                if (isActivo)
                  TextButton.icon(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'Eliminar',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed:
                        () => confirmarRecuperarEliminar(
                          context,
                          'Eliminar Cliente',
                          '¿Estás seguro de que deseas eliminar este cliente?',
                          () {
                            context.read<ClientesBloc>().add(
                              ActualizarEstadoCliente(
                                documento: cliente.documento,
                                nuevoEstado: 0,
                              ),
                            );
                          },
                        ),
                  )
                else
                  TextButton.icon(
                    icon: const Icon(
                      Icons.restore,
                      size: 16,
                      color: Colors.green,
                    ),
                    label: const Text(
                      'Restaurar',
                      style: TextStyle(color: Colors.green),
                    ),
                    onPressed:
                        () => confirmarRecuperarEliminar(
                          context,
                          'Restaurar Cliente',
                          '¿Estás seguro de que deseas restaurar este cliente?',
                          () {
                            context.read<ClientesBloc>().add(
                              ActualizarEstadoCliente(
                                documento: cliente.documento,
                                nuevoEstado: 1,
                              ),
                            );
                          },
                        ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
