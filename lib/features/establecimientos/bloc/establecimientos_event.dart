part of 'establecimientos_bloc.dart';

abstract class EstablecimientosEvent extends Equatable {
  const EstablecimientosEvent();

  @override
  List<Object> get props => [];
}

class CargarEstablecimientos extends EstablecimientosEvent {
  final int showEliminados; // 0 o 1
  const CargarEstablecimientos({this.showEliminados = 0});

  @override
  List<Object> get props => [showEliminados];
}

class BuscarEstablecimientosLocal extends EstablecimientosEvent {
  final String query;
  const BuscarEstablecimientosLocal(this.query);

  @override
  List<Object> get props => [query];
}

class ActualizarEstadoEstablecimiento extends EstablecimientosEvent {
  final int establecimiento;
  final int nuevoEstado;
  const ActualizarEstadoEstablecimiento({
    required this.establecimiento,
    required this.nuevoEstado,
  });
  @override
  List<Object> get props => [establecimiento, nuevoEstado];
}
