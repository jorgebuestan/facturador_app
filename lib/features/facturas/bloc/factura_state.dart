part of 'factura_bloc.dart';

enum FacturaStatus {
  initial,
  loading,
  loaded,
  saving,
  success,
  error,
  validation,
}

class FacturaState extends Equatable {
  final FacturaStatus status;

  final List<PuntosVentasModel> puntosVentas;
  final List<ClienteModel> clientes;
  final List<FormasPagoModel> formasPago;
  final List<ProductosModel> productos;
  final List<DetalleFacturaItems> detalleFacturaItems;

  final ClienteModel? clienteSeleccionado;
  final PuntosVentasModel? puntoVentaSeleccionado;
  final FormasPagoModel? formaPagoSeleccionada;
  final DateTime? fechaFactura;
  final String? errorMessage;
  final String? observacion;

  const FacturaState({
    this.status = FacturaStatus.initial,
    this.puntosVentas = const [],
    this.clientes = const [],
    this.formasPago = const [],
    this.productos = const [],
    this.detalleFacturaItems = const [],
    this.clienteSeleccionado,
    this.puntoVentaSeleccionado,
    this.formaPagoSeleccionada,
    this.fechaFactura,
    this.errorMessage = '',
    this.observacion = '',
  });

  @override
  String toString() {
    return 'FacturaState(status: clienteSeleccionado: $clienteSeleccionado, puntoVentaSeleccionado: $puntoVentaSeleccionado, formaPagoSeleccionada: $formaPagoSeleccionada, fechaFactura: $fechaFactura, errorMessage: $errorMessage, observacion: $observacion)'
        'items: $detalleFacturaItems';
  }

  double get subtotalGeneral =>
      detalleFacturaItems.fold(0, (sum, item) => sum + item.subtotal);

  double get totalDescuento =>
      detalleFacturaItems.fold(0, (sum, item) => sum + (item.descuento ?? 0));

  /// Getter para el desglose de IVA.
  /// Devuelve un mapa donde la clave es la descripción del IVA (ej. "15%")
  /// y el valor es la suma de los subtotales de los productos con esa tarifa.
  Map<String, double> get desgloseBaseImponible {
    final Map<String, double> bases = {};
    for (final item in detalleFacturaItems) {
      final key = item.ivaOption.descripcion;
      bases.update(
        key,
        (value) => value + item.subtotal,
        ifAbsent: () => item.subtotal,
      );
    }
    return bases;
  }

  /// Getter para el desglose del valor del IVA.
  /// Devuelve un mapa donde la clave es la descripción del IVA y el valor es el total de IVA para esa tarifa.
  Map<String, double> get desgloseValorIva {
    final Map<String, double> valoresIva = {};
    for (final item in detalleFacturaItems) {
      final key = item.ivaOption.descripcion;
      valoresIva.update(
        key,
        (value) => value + item.ivaValue,
        ifAbsent: () => item.ivaValue,
      );
    }
    return valoresIva;
  }

  // double get totalGeneral {
  //   return (subtotalGeneral - totalDescuento) +
  //       desgloseValorIva.values.fold(0, (sum, val) => sum + val);
  // }

  double get totalGeneral =>
      detalleFacturaItems.fold(0, (sum, item) => sum + item.totalConIva);

  FacturaState copyWith({
    FacturaStatus? status,
    List<PuntosVentasModel>? puntosVentas,
    List<ClienteModel>? clientes,
    List<FormasPagoModel>? formasPago,
    List<ProductosModel>? productos,
    List<DetalleFacturaItems>? detalleFacturaItems,
    ClienteModel? clienteSeleccionado,
    PuntosVentasModel? puntoVentaSeleccionado,
    FormasPagoModel? formaPagoSeleccionada,
    DateTime? fechaFactura,
    String? errorMessage,
    String? observacion,
  }) {
    return FacturaState(
      status: status ?? this.status,
      puntosVentas: puntosVentas ?? this.puntosVentas,
      clientes: clientes ?? this.clientes,
      formasPago: formasPago ?? this.formasPago,
      productos: productos ?? this.productos,
      clienteSeleccionado: clienteSeleccionado ?? this.clienteSeleccionado,
      puntoVentaSeleccionado:
          puntoVentaSeleccionado ?? this.puntoVentaSeleccionado,
      formaPagoSeleccionada:
          formaPagoSeleccionada ?? this.formaPagoSeleccionada,
      errorMessage: errorMessage ?? this.errorMessage,
      detalleFacturaItems: detalleFacturaItems ?? this.detalleFacturaItems,
      fechaFactura: fechaFactura ?? this.fechaFactura,
      observacion: observacion ?? this.observacion,
    );
  }

  @override
  List<Object?> get props => [
    status,
    puntosVentas,
    clientes,
    formasPago,
    productos,
    detalleFacturaItems,
    clienteSeleccionado,
    puntoVentaSeleccionado,
    formaPagoSeleccionada,
    errorMessage,
    fechaFactura,
    observacion,
  ];
}
