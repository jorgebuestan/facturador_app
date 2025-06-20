part of 'punto_venta_bloc.dart';

abstract class PuntoVentaEvent extends Equatable {
  const PuntoVentaEvent();

  @override
  List<Object> get props => [];
}

class CargarPuntoVenta extends PuntoVentaEvent {
  final int showEliminados; // 0 o 1
  const CargarPuntoVenta({this.showEliminados = 0});

  @override
  List<Object> get props => [showEliminados];
}

class BuscarPuntoVentaLocal extends PuntoVentaEvent {
  final String query;
  const BuscarPuntoVentaLocal(this.query);

  @override
  List<Object> get props => [query];
}

class ActualizarEstadoPuntoVenta extends PuntoVentaEvent {
  final int comprobante;
  final int establecimiento;
  final int puntoVenta;
  final int nuevoEstado;

  const ActualizarEstadoPuntoVenta({
    required this.comprobante,
    required this.establecimiento,
    required this.puntoVenta,
    required this.nuevoEstado,
  });
  @override
  List<Object> get props => [
    comprobante,
    establecimiento,
    puntoVenta,
    nuevoEstado,
  ];
}
