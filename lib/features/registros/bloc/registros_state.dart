part of 'registros_bloc.dart';

class RegistrosState extends Equatable {
  final List<PuntosVentasModel> puntosVentas;
  final List<ClienteModel> clientes;
  final List<FormasPagoModel> formasPago;
  final List<ProductosModel> productos;

  final ClienteModel? clienteSeleccionado;
  final PuntosVentasModel? puntoVentaSeleccionado;
  final FormasPagoModel? formaPagoSeleccionada;
  final ProductosModel? productoSeleccionado;

  const RegistrosState({
    this.puntosVentas = const [],
    this.clientes = const [],
    this.formasPago = const [],
    this.productos = const [],
    this.clienteSeleccionado,
    this.puntoVentaSeleccionado,
    this.formaPagoSeleccionada,
    this.productoSeleccionado,
  });

  RegistrosState copyWith({
    List<PuntosVentasModel>? puntosVentas,
    List<ClienteModel>? clientes,
    List<FormasPagoModel>? formasPago,
    List<ProductosModel>? productos,
    ClienteModel? clienteSeleccionado,
    PuntosVentasModel? puntoVentaSeleccionado,
    FormasPagoModel? formaPagoSeleccionada,
    ProductosModel? productoSeleccionado,
  }) {
    return RegistrosState(
      puntosVentas: puntosVentas ?? this.puntosVentas,
      clientes: clientes ?? this.clientes,
      formasPago: formasPago ?? this.formasPago,
      productos: productos ?? this.productos,
      clienteSeleccionado: clienteSeleccionado ?? this.clienteSeleccionado,
      puntoVentaSeleccionado:
          puntoVentaSeleccionado ?? this.puntoVentaSeleccionado,
      formaPagoSeleccionada:
          formaPagoSeleccionada ?? this.formaPagoSeleccionada,
      productoSeleccionado: productoSeleccionado ?? this.productoSeleccionado,
    );
  }

  @override
  List<Object?> get props => [
    puntosVentas,
    clientes,
    formasPago,
    productos,
    clienteSeleccionado,
    puntoVentaSeleccionado,
    formaPagoSeleccionada,
    productoSeleccionado,
  ];
}

class RegistrosInitial extends RegistrosState {}

class RegistrosLoading extends RegistrosState {}

class RegistrosLoaded extends RegistrosState {}
