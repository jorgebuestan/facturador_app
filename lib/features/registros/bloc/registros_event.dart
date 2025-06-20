part of 'registros_bloc.dart';

abstract class RegistrosEvent extends Equatable {
  const RegistrosEvent();

  @override
  List<Object> get props => [];
}

class CargarClientes extends RegistrosEvent {}

class CargarPuntosVentas extends RegistrosEvent {}

class CargarFormasPago extends RegistrosEvent {}

class CargarProductos extends RegistrosEvent {}

class SeleccionarCliente extends RegistrosEvent {
  final ClienteModel cliente;

  const SeleccionarCliente(this.cliente);

  @override
  List<Object> get props => [cliente];
}

class SeleccionarPuntoVenta extends RegistrosEvent {
  final PuntosVentasModel puntoVenta;

  const SeleccionarPuntoVenta(this.puntoVenta);

  @override
  List<Object> get props => [puntoVenta];
}

class SeleccionarFormaPago extends RegistrosEvent {
  final FormasPagoModel formaPago;

  const SeleccionarFormaPago(this.formaPago);

  @override
  List<Object> get props => [formaPago];
}

class SeleccionarProducto extends RegistrosEvent {
  final ProductosModel producto;

  const SeleccionarProducto(this.producto);

  @override
  List<Object> get props => [producto];
}
