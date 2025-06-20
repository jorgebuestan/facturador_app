import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';

part 'punto_venta_event.dart';
part 'punto_venta_state.dart';

class PuntoVentaBloc extends Bloc<PuntoVentaEvent, PuntoVentaState> {
  final PuntosVentasRepository _puntosVentasRepository;
  final AuthBloc _authBloc;
  PuntoVentaBloc({
    required PuntosVentasRepository puntosVentasRepository,
    required AuthBloc authBloc,
  }) : _puntosVentasRepository = puntosVentasRepository,
       _authBloc = authBloc,
       super(PuntoVentaInitial()) {
    on<CargarPuntoVenta>(_onCargarPuntosVentas);
    on<BuscarPuntoVentaLocal>(_onBuscarPuntosVentasLocal);
    on<ActualizarEstadoPuntoVenta>(_onActualizarEstadoPuntoVenta);
  }

  Future<void> _onCargarPuntosVentas(
    CargarPuntoVenta event,
    Emitter<PuntoVentaState> emit,
  ) async {
    emit(PuntoVentaLoading());
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final puntosVentas = await _puntosVentasRepository.obtenerPuntosVentas(
        ruc: ruc,
      );

      if (puntosVentas.isEmpty) {
        emit(PuntoVentaAccionFailure('No se encontraron puntos de venta'));
        emit(
          PuntoVentaLoaded(
            masterList: [],
            filteredList: [],
            showEliminados: event.showEliminados,
          ),
        );
        return;
      }

      final filtered =
          puntosVentas
              .where((puntoVenta) => puntoVenta.estado != event.showEliminados)
              .toList();
      emit(
        PuntoVentaLoaded(
          masterList: filtered,
          filteredList: filtered,
          showEliminados: event.showEliminados,
        ),
      );
    } catch (e) {
      emit(PuntoVentaAccionFailure(e.toString()));
    }
  }

  Future<void> _onBuscarPuntosVentasLocal(
    BuscarPuntoVentaLocal event,
    Emitter<PuntoVentaState> emit,
  ) async {
    try {
      if (state is PuntoVentaLoaded) {
        final currentState = state as PuntoVentaLoaded;
        final filteredList =
            currentState.masterList
                .where(
                  (punto) =>
                      punto.numeroEstablecimiento
                          .toString()
                          .toLowerCase()
                          .contains(event.query.toLowerCase()) ||
                      punto.nombreComercial.toLowerCase().contains(
                        event.query.toLowerCase(),
                      ) ||
                      punto.numeroPuntoVenta.toString().toLowerCase().contains(
                        event.query.toLowerCase(),
                      ),
                )
                .toList();
        emit(currentState.copyWith(filteredList: filteredList));
      }
    } catch (e) {
      emit(PuntoVentaAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarEstadoPuntoVenta(
    ActualizarEstadoPuntoVenta event,
    Emitter<PuntoVentaState> emit,
  ) async {
    final currentState = state;
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final success = await _puntosVentasRepository.actualizarEstadoPuntoVenta(
        ruc: ruc,
        numeroEstablecimiento: event.establecimiento,
        idTipoComprobante: event.comprobante,
        numeroPuntoVenta: event.puntoVenta,
        estado: event.nuevoEstado,
      );
      if (success) {
        emit(PuntoVentaAccionSuccess('Estado actualizado correctamente'));
        if (currentState is PuntoVentaLoaded) {
          add(CargarPuntoVenta(showEliminados: currentState.showEliminados));
        }
      } else {
        emit(
          PuntoVentaAccionFailure(
            'Error al actualizar el estado del punto de venta',
          ),
        );
        if (currentState is PuntoVentaLoaded) {
          emit(currentState);
        }
      }
    } catch (e) {
      emit(PuntoVentaAccionFailure(e.toString()));
      if (currentState is PuntoVentaLoaded) {
        emit(currentState);
      }
    }
  }
}
