part of 'factura_bloc.dart';

abstract class FacturaEvent extends Equatable {
  const FacturaEvent();

  @override
  List<Object> get props => [];
}

class CargaDatosFactura extends FacturaEvent {}

class ReiniciarFactura extends FacturaEvent {}

class SeleccionarCliente extends FacturaEvent {
  final ClienteModel cliente;

  const SeleccionarCliente(this.cliente);

  @override
  List<Object> get props => [cliente];
}

class SeleccionarPuntoVenta extends FacturaEvent {
  final PuntosVentasModel puntoVenta;

  const SeleccionarPuntoVenta(this.puntoVenta);

  @override
  List<Object> get props => [puntoVenta];
}

class SeleccionarFormaPago extends FacturaEvent {
  final FormasPagoModel formaPago;

  const SeleccionarFormaPago(this.formaPago);

  @override
  List<Object> get props => [formaPago];
}

class SeleccionarFechaFactura extends FacturaEvent {
  final DateTime fecha;

  const SeleccionarFechaFactura(this.fecha);

  @override
  List<Object> get props => [fecha];
}

class ObservacionFactura extends FacturaEvent {
  final String observacion;

  const ObservacionFactura(this.observacion);

  @override
  List<Object> get props => [observacion];
}

// Eventos del carrito para agregar productos a la factura
class AgregarProducto extends FacturaEvent {
  final ProductosModel producto;

  const AgregarProducto({required this.producto});

  @override
  List<Object> get props => [producto];
}

class EliminarProducto extends FacturaEvent {
  final ProductosModel item;

  const EliminarProducto(this.item);

  @override
  List<Object> get props => [item];
}

class ActualizarProducto extends FacturaEvent {
  final DetalleFacturaItems actItem;

  const ActualizarProducto({required this.actItem});

  @override
  List<Object> get props => [actItem];
}

class IncrementarCantidad extends FacturaEvent {
  final DetalleFacturaItems item;

  const IncrementarCantidad(this.item);

  @override
  List<Object> get props => [item];
}

class DecrementarCantidad extends FacturaEvent {
  final DetalleFacturaItems item;

  const DecrementarCantidad(this.item);

  @override
  List<Object> get props => [item];
}

class LimpiarFactura extends FacturaEvent {}

class GuardarFactura extends FacturaEvent {}
