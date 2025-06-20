import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:logger/logger.dart';

part 'factura_list_event.dart';
part 'factura_list_state.dart';

class FacturaListBloc extends Bloc<FacturaListEvent, FacturaListState> {
  final FacturaRepository _facturaRepository;
  final ClienteRepository _clientesRepository;
  final AuthBloc _authBloc;

  FacturaListBloc({
    required FacturaRepository facturaRepository,
    required ClienteRepository clientesRepository,
    required AuthBloc authBloc,
  }) : _facturaRepository = facturaRepository,
       _clientesRepository = clientesRepository,
       _authBloc = authBloc,
       super(FacturaListInitial()) {
    on<CargarFacturas>(_onCargarFacturas);
  }

  Future<void> _onCargarFacturas(
    CargarFacturas event,
    Emitter<FacturaListState> emit,
  ) async {
    emit(FacturaListLoading());
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final clientes = await _clientesRepository.obtenerTodosClientes(ruc: ruc);
      Logger().d('Clientes obtenidos: ${clientes.length}');
      final facturas = await _facturaRepository.obtenerFacturas(ruc: ruc);
      if (facturas.isEmpty && clientes.isEmpty) {
        emit(FacturaListAccionFailure('No se encontraron facturas'));
        emit(FacturaListLoaded(masterList: [], filteredList: []));
        return;
      }

      final facturasConNombre = mapearFacturasConClientes(
        facturas: facturas,
        clientes: clientes,
      );

      emit(
        FacturaListLoaded(
          masterList: facturasConNombre,
          filteredList: facturasConNombre,
        ),
      );
    } catch (e) {
      Logger().e('Error al cargar las facturas: $e');
      emit(FacturaListAccionFailure(e.toString()));
    }
  }

  List<FacturaConCliente> mapearFacturasConClientes({
    required List<FacturaListadoModel> facturas,
    required List<ClienteModel> clientes,
  }) {
    final listaMapeada =
        facturas.map((factura) {
          final cliente = clientes.firstWhere(
            (c) => c.id == factura.idCliente,
            orElse:
                () => ClienteModel(
                  id: 0,
                  nombres: 'Desconocido',
                  idUsuario: 0,
                  idTipoDocumento: 0,
                  documento: '',
                  estado: 0,
                ),
          );

          final nombre =
              cliente.idTipoDocumento == 2
                  ? cliente.razonSocial ?? 'Desconocido'
                  : '${cliente.nombres} ${cliente.apellidos}';

          return FacturaConCliente(factura: factura, cliente: nombre);
        }).toList();

    // Ordenar por fecha descendente (más reciente primero)
    listaMapeada.sort((a, b) {
      final fechaA =
          DateTime.tryParse(a.factura.fechaFactura) ?? DateTime(1900);
      final fechaB =
          DateTime.tryParse(b.factura.fechaFactura) ?? DateTime(1900);
      return fechaB.compareTo(fechaA); // Descendente
    });

    return listaMapeada;
  }
}
