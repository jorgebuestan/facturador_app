import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:logger/logger.dart';

part 'factura_list_event.dart';
part 'factura_list_state.dart';

class FacturaListBloc extends Bloc<FacturaListEvent, FacturaListState> {
  final FacturaRepository _facturaRepository;
  final AuthBloc _authBloc;

  FacturaListBloc({
    required FacturaRepository facturaRepository,
    required ClienteRepository clientesRepository,
    required AuthBloc authBloc,
  }) : _facturaRepository = facturaRepository,
       _authBloc = authBloc,
       super(FacturaListInitial()) {
    on<CargarFacturas>(_onCargarFacturas);
    on<FiltroDeEstadoCambiado>(_onFiltroDeEstadoCambiado);
    on<FiltroDeFechaCambiado>(_onFiltroDeFechaCambiado);
    on<BuscarFacturasReportes>(_onBuscarFacturasReportes);
  }

  Future<void> _onCargarFacturas(
    CargarFacturas event,
    Emitter<FacturaListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FacturaListLoaded) {
      emit(FacturaListLoading()); // Muestra el loader solo la primera vez
    }
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';

      final loadedState =
          state is FacturaListLoaded ? (state as FacturaListLoaded) : null;

      final status = loadedState?.selectedStatus ?? InvoiceStatus.aprobada;
      final dateType =
          loadedState?.selectedDateFilterType ?? DateFilterType.hoy;
      final customStart = loadedState?.customStartDate;
      final customEnd = loadedState?.customEndDate;

      // Calcula las fechas para la API
      final dateRange = _calculateDateRange(dateType, customStart, customEnd);

      final facturas = await _facturaRepository.obtenerFacturas(
        ruc: ruc,
        estado: status == InvoiceStatus.todas ? 0 : status.index,
        fechaInicio: dateRange['start'],
        fechaFin: dateRange['end'],
      );

      emit(
        FacturaListLoaded(
          facturas: facturas,
          filteredList: facturas,
          selectedStatus: status,
          selectedDateFilterType: dateType,
          customStartDate: customStart,
          customEndDate: customEnd,
        ),
      );
    } catch (e) {
      Logger().e('Error al cargar las facturas: $e');
      emit(FacturaListAccionFailure(e.toString()));
    }
  }

  void _onFiltroDeEstadoCambiado(
    FiltroDeEstadoCambiado event,
    Emitter<FacturaListState> emit,
  ) {
    if (state is FacturaListLoaded) {
      final currentState = state as FacturaListLoaded;
      // Actualizamos el estado con la nueva selección Y disparamos la recarga
      emit(currentState.copyWith(selectedStatus: event.nuevoEstado));
      add(CargarFacturas());
    }
  }

  void _onFiltroDeFechaCambiado(
    FiltroDeFechaCambiado event,
    Emitter<FacturaListState> emit,
  ) {
    if (state is FacturaListLoaded) {
      final currentState = state as FacturaListLoaded;
      emit(
        currentState.copyWith(
          selectedDateFilterType: event.nuevoTipo,
          customStartDate: event.startDate,
          customEndDate: event.endDate,
        ),
      );
      add(CargarFacturas());
    }
  }

  Map<String, String?> _calculateDateRange(
    DateFilterType type,
    DateTime? start,
    DateTime? end,
  ) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate;

    switch (type) {
      case DateFilterType.hoy:
        startDate = DateTime(now.year, now.month, now.day);
        endDate = startDate;
        break;
      case DateFilterType.ayer:
        final yesterday = now.subtract(const Duration(days: 1));
        startDate = DateTime(yesterday.year, yesterday.month, yesterday.day);
        endDate = startDate;
        break;
      case DateFilterType.semana:
        startDate = now.subtract(const Duration(days: 6));
        endDate = now;
        break;
      case DateFilterType.mes:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0); // Último día del mes
        break;
      case DateFilterType.custom:
        if (start != null && end != null) {
          return {
            'start': start.toIso8601String().substring(0, 10),
            'end': end.toIso8601String().substring(0, 10),
          };
        }
        return {'start': null, 'end': null};
    }
    return {
      'start': startDate.toIso8601String().substring(0, 10),
      'end': endDate.toIso8601String().substring(0, 10),
    };
  }

  void _onBuscarFacturasReportes(
    BuscarFacturasReportes event,
    Emitter<FacturaListState> emit,
  ) {
    if (state is FacturaListLoaded) {
      final currentState = state as FacturaListLoaded;
      final filteredList =
          currentState.facturas.where((factura) {
            return factura.cliente.razonSocial!.toLowerCase().contains(
                  event.query.toLowerCase(),
                ) ||
                factura.cliente.nombres!.toLowerCase().contains(
                  event.query.toLowerCase(),
                ) ||
                factura.cliente.documento.toLowerCase().contains(
                  event.query.toLowerCase(),
                );
          }).toList();

      emit(currentState.copyWith(filteredList: filteredList));
    }
  }
}
