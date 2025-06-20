import 'package:equatable/equatable.dart';

class FacturaListadoModel extends Equatable {
  final double id;
  final double idUsuario;
  final double idCliente;
  final String idTipoComprobante;
  final String numeroEstablecimiento;
  final String numeroPuntoVenta;
  final String secuencia;
  final double totalCobrar;
  final int idEstadoDocumento;
  final String fechaFactura;
  final String observaciones;

  const FacturaListadoModel({
    required this.id,
    required this.idUsuario,
    required this.idCliente,
    required this.idTipoComprobante,
    required this.numeroEstablecimiento,
    required this.numeroPuntoVenta,
    required this.secuencia,
    required this.totalCobrar,
    required this.idEstadoDocumento,
    required this.fechaFactura,
    required this.observaciones,
  });

  @override
  List<Object?> get props => [
    id,
    idUsuario,
    idCliente,
    idTipoComprobante,
    numeroEstablecimiento,
    numeroPuntoVenta,
    secuencia,
    totalCobrar,
    idEstadoDocumento,
    fechaFactura,
    observaciones,
  ];

  factory FacturaListadoModel.fromJson(Map<String, dynamic> json) {
    return FacturaListadoModel(
      id: (json['id'] as num).toDouble(),
      idUsuario: (json['id_usuario'] as num).toDouble(),
      idCliente: (json['id_cliente'] as num).toDouble(),
      idTipoComprobante: json['id_tipo_comprobante'] ?? '',
      numeroEstablecimiento: json['numero_establecimiento'] ?? '',
      numeroPuntoVenta: json['numero_punto_venta'] ?? '',
      secuencia: json['secuencia'] ?? '',
      totalCobrar: (json['total_cobrar'] as num).toDouble(),
      idEstadoDocumento: json['id_estado_documento'] ?? 0,
      fechaFactura: json['fecha_factura'] ?? '',
      observaciones: json['observaciones'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario': idUsuario,
      'id_cliente': idCliente,
      'id_tipo_comprobante': idTipoComprobante,
      'numero_establecimiento': numeroEstablecimiento,
      'numero_punto_venta': numeroPuntoVenta,
      'secuencia': secuencia,
      'total_cobrar': totalCobrar,
      'id_estado_documento': idEstadoDocumento,
      'fecha_factura': fechaFactura,
      'observaciones': observaciones,
    };
  }

  FacturaListadoModel copyWith({
    double? id,
    double? idUsuario,
    double? idCliente,
    String? idTipoComprobante,
    String? numeroEstablecimiento,
    String? numeroPuntoVenta,
    String? secuencia,
    double? totalCobrar,
    int? idEstadoDocumento,
    String? fechaFactura,
    String? observaciones,
  }) {
    return FacturaListadoModel(
      id: id ?? this.id,
      idUsuario: idUsuario ?? this.idUsuario,
      idCliente: idCliente ?? this.idCliente,
      idTipoComprobante: idTipoComprobante ?? this.idTipoComprobante,
      numeroEstablecimiento:
          numeroEstablecimiento ?? this.numeroEstablecimiento,
      numeroPuntoVenta: numeroPuntoVenta ?? this.numeroPuntoVenta,
      secuencia: secuencia ?? this.secuencia,
      totalCobrar: totalCobrar ?? this.totalCobrar,
      idEstadoDocumento: idEstadoDocumento ?? this.idEstadoDocumento,
      fechaFactura: fechaFactura ?? this.fechaFactura,
      observaciones: observaciones ?? this.observaciones,
    );
  }
}

class FacturaConCliente extends Equatable {
  final FacturaListadoModel factura;
  final String cliente;

  const FacturaConCliente({required this.factura, required this.cliente});

  @override
  List<Object?> get props => [factura, cliente];

  factory FacturaConCliente.fromJson(Map<String, dynamic> json) {
    return FacturaConCliente(
      factura: FacturaListadoModel.fromJson(json['factura']),
      cliente: json['cliente'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'factura': factura.toJson(), 'cliente': cliente};
  }

  FacturaConCliente copyWith({FacturaListadoModel? factura, String? cliente}) {
    return FacturaConCliente(
      factura: factura ?? this.factura,
      cliente: cliente ?? this.cliente,
    );
  }
}
