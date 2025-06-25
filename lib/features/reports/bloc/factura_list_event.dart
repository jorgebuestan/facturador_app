part of 'factura_list_bloc.dart';

abstract class FacturaListEvent extends Equatable {
  const FacturaListEvent();

  @override
  List<Object> get props => [];
}

class CargarFacturas extends FacturaListEvent {
  const CargarFacturas();
}

class FiltroDeEstadoCambiado extends FacturaListEvent {
  final InvoiceStatus nuevoEstado;
  const FiltroDeEstadoCambiado(this.nuevoEstado);
}

class FiltroDeFechaCambiado extends FacturaListEvent {
  final DateFilterType nuevoTipo;
  final DateTime? startDate;
  final DateTime? endDate;
  const FiltroDeFechaCambiado(this.nuevoTipo, {this.startDate, this.endDate});
}

class BuscarFacturasReportes extends FacturaListEvent {
  final String query;
  const BuscarFacturasReportes(this.query);

  @override
  List<Object> get props => [query];
}
