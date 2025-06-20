import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';

part 'clientes_event.dart';
part 'clientes_state.dart';

class ClientesBloc extends Bloc<ClientesEvent, ClientesState> {
  final ClienteRepository _clienteRepository;
  final AuthBloc _authBloc;

  ClientesBloc({
    required ClienteRepository clienteRepository,
    required AuthBloc authBloc,
  }) : _clienteRepository = clienteRepository,
       _authBloc = authBloc,
       super(ClientesInitial()) {
    on<CargarClientes>(_onObtenerClientes);
    on<BuscarClientesLocal>(_onBuscarClientesLocal);
    on<ActualizarEstadoCliente>(_onActualizarEstadoCliente);
    on<RegistrarCliente>(_onRegistrarCliente);
    on<ActualizarCliente>(_onActualizarCliente);
  }

  Future<void> _onObtenerClientes(
    CargarClientes event,
    Emitter<ClientesState> emit,
  ) async {
    emit(ClientesLoading()); // Emitimos el estado de carga genérico
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final clientes = await _clienteRepository.obtenerTodosClientes(ruc: ruc);

      if (clientes.isEmpty) {
        emit(ClienteAccionFailure('No se encontraron clientes'));
        emit(
          ClienteLoaded(
            masterList: [],
            filteredList: [],
            showEliminados: event.showEliminados,
          ),
        );
        return;
      }

      final filtered =
          clientes.where((cliente) {
            return cliente.estado != event.showEliminados;
          }).toList();

      emit(
        ClienteLoaded(
          masterList: filtered,
          filteredList: filtered,
          showEliminados: event.showEliminados,
        ),
      );
      // Emitimos el estado de éxito genérico
    } catch (e) {
      emit(ClienteAccionFailure(e.toString()));
      // Emitimos el estado de error genérico
    }
  }

  void _onBuscarClientesLocal(
    BuscarClientesLocal event,
    Emitter<ClientesState> emit,
  ) {
    try {
      if (state is ClienteLoaded) {
        final currentState = state as ClienteLoaded;

        if (event.query.isEmpty) {
          // Si la consulta está vacía, devolvemos la lista completa
          emit(currentState.copyWith(filteredList: currentState.masterList));
          return;
        } else {
          // Filtramos la lista de clientes
          final filteredList =
              currentState.masterList.where((cliente) {
                return cliente.documento.toLowerCase().contains(event.query) ||
                    cliente.nombres!.toLowerCase().contains(event.query) ||
                    cliente.apellidos!.toLowerCase().contains(event.query) ||
                    cliente.razonSocial!.toLowerCase().contains(event.query);
              }).toList();

          // Emitimos el nuevo estado con la lista filtrada
          emit(currentState.copyWith(filteredList: filteredList));
        }
      }
    } catch (e) {
      emit(ClienteAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarEstadoCliente(
    ActualizarEstadoCliente event,
    Emitter<ClientesState> emit,
  ) async {
    final currentState = state;
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final result = await _clienteRepository.actualizarEstadoCliente(
        ruc: ruc,
        documento: event.documento,
        estado: event.nuevoEstado,
      );

      if (result) {
        emit(ClienteAccionSuccess('Estado actualizado correctamente'));
        if (currentState is ClienteLoaded) {
          add(CargarClientes(showEliminados: currentState.showEliminados));
        }
      } else {
        emit(
          ClienteAccionFailure('No se pudo actualizar el estado del cliente'),
        );
        if (currentState is ClienteLoaded) {
          emit(
            currentState,
          ); // Reemitir estado anterior si no se pudo actualizar
        }
      }
    } catch (e) {
      emit(ClienteAccionFailure(e.toString()));
      if (currentState is ClienteLoaded) {
        emit(currentState); // Reemitir estado anterior si ocurre error
      }
    }
  }

  Future<void> _onRegistrarCliente(
    RegistrarCliente event,
    Emitter<ClientesState> emit,
  ) async {
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      event.data['ruc'] = ruc; // Aseguramos que el RUC esté en los datos
      final cliente = await _clienteRepository.registrarCliente(
        data: event.data,
      );

      emit(ClienteAccionSuccess('Cliente registrado correctamente'));
      add(CargarClientes(showEliminados: 0));
    } catch (e) {
      emit(ClienteAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarCliente(
    ActualizarCliente event,
    Emitter<ClientesState> emit,
  ) async {
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      event.data['ruc'] = ruc; // Aseguramos que el RUC esté en los datos
      final cliente = await _clienteRepository.actualizarInformacionCliente(
        data: event.data,
      );

      emit(ClienteAccionSuccess('Cliente actualizado correctamente'));
      add(CargarClientes(showEliminados: 0));
    } catch (e) {
      emit(ClienteAccionFailure(e.toString()));
    }
  }
}
