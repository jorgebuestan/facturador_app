import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/controller/repositories/establecimiento_repository.dart';

part 'establecimientos_event.dart';
part 'establecimientos_state.dart';

class EstablecimientosBloc
    extends Bloc<EstablecimientosEvent, EstablecimientosState> {
  final EstablecimientoRepository _establecimientoRepository;
  final AuthBloc _authBloc;
  EstablecimientosBloc({
    required EstablecimientoRepository establecimientoRepository,
    required AuthBloc authBloc,
  }) : _establecimientoRepository = establecimientoRepository,
       _authBloc = authBloc,
       // Initial state
       super(EstablecimientosInitial()) {
    on<CargarEstablecimientos>(_onCargarEstablecimientos);
    on<BuscarEstablecimientosLocal>(_onBuscarEstablecimientosLocal);
    on<ActualizarEstadoEstablecimiento>(_onActualizarEstadoProducto);
  }

  Future<void> _onCargarEstablecimientos(
    CargarEstablecimientos event,
    Emitter<EstablecimientosState> emit,
  ) async {
    emit(EstablecimientosLoading());
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final establecimientos = await _establecimientoRepository
          .obtenerEstablecimientos(ruc: ruc);

      if (establecimientos.isEmpty) {
        emit(
          EstablecimientosAccionFailure('No se encontraron establecimientos'),
        );
        emit(
          EstablecimientosLoaded(
            masterList: [],
            filteredList: [],
            showEliminados: event.showEliminados,
          ),
        );
        return;
      }

      final filtered =
          establecimientos
              .where(
                (establecimiento) =>
                    establecimiento.estado != event.showEliminados,
              )
              .toList();
      emit(
        EstablecimientosLoaded(
          masterList: filtered,
          filteredList: filtered,
          showEliminados: event.showEliminados,
        ),
      );
    } catch (e) {
      emit(EstablecimientosAccionFailure(e.toString()));
    }
  }

  Future<void> _onBuscarEstablecimientosLocal(
    BuscarEstablecimientosLocal event,
    Emitter<EstablecimientosState> emit,
  ) async {
    try {
      if (state is EstablecimientosLoaded) {
        final currentState = state as EstablecimientosLoaded;
        final filteredList =
            currentState.masterList
                .where(
                  (establecimiento) =>
                      establecimiento.nombreComercial.toLowerCase().contains(
                        event.query.toLowerCase(),
                      ) ||
                      establecimiento.numeroEstablecimiento.toString().contains(
                        event.query.toLowerCase(),
                      ),
                )
                .toList();
        emit(currentState.copyWith(filteredList: filteredList));
      }
    } catch (e) {
      emit(EstablecimientosAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarEstadoProducto(
    ActualizarEstadoEstablecimiento event,
    Emitter<EstablecimientosState> emit,
  ) async {
    final currentState = state;
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final result = await _establecimientoRepository
          .actualizarEstadoEstablecimiento(
            numero: event.establecimiento,
            estado: event.nuevoEstado,
            ruc: ruc,
          );

      if (result) {
        emit(EstablecimientosAccionSuccess('Estado actualizado correctamente'));

        if (currentState is EstablecimientosLoaded) {
          add(
            CargarEstablecimientos(showEliminados: currentState.showEliminados),
          );
        }
      } else {
        emit(
          EstablecimientosAccionFailure(
            'No se pudo actualizar el estado del establecimiento',
          ),
        );
        if (currentState is EstablecimientosLoaded) {
          emit(currentState);
        }
      }
    } catch (e) {
      emit(EstablecimientosAccionFailure(e.toString()));
      if (currentState is EstablecimientosLoaded) {
        emit(currentState);
      }
    }
  }
}
