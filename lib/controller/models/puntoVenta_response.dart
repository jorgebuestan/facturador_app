import 'package:equatable/equatable.dart';

class PuntosVentasModel extends Equatable {
  final int id;
  final int idUsuario;
  final int idTipoComprobante;
  final int numeroEstablecimiento;
  final int numeroPuntoVenta;
  final int secuencia;
  final String nombreComercial;
  final String direccion;
  final String? extensionLogo;
  final String? logo;
  final int estado;

  PuntosVentasModel({
    required this.id,
    required this.idUsuario,
    required this.idTipoComprobante,
    required this.numeroEstablecimiento,
    required this.numeroPuntoVenta,
    required this.secuencia,
    required this.nombreComercial,
    required this.direccion,
    required this.estado,
    this.extensionLogo,
    this.logo,
  });

  @override
  List<Object?> get props => [
    id,
    idUsuario,
    idTipoComprobante,
    numeroEstablecimiento,
    numeroPuntoVenta,
    secuencia,
    nombreComercial,
    direccion,
    estado,
    extensionLogo,
    logo,
  ];

  factory PuntosVentasModel.fromJson(Map<String, dynamic> json) {
    return PuntosVentasModel(
      id: json['id'] ?? 0,
      idUsuario: json['id_usuario'] ?? 0,
      idTipoComprobante: json['id_tipo_comprobante'] ?? 0,
      numeroEstablecimiento: json['numero_establecimiento'] ?? 0,
      numeroPuntoVenta: json['numero_punto_venta'] ?? 0,
      secuencia: json['secuencia'] ?? 0,
      nombreComercial: json['nombre_comercial'] ?? '',
      direccion: json['direccion'] ?? '',
      extensionLogo: json['extension_logo'] ?? '',
      logo: json['logo'] ?? '',
      estado: json['estado'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario': idUsuario,
      'id_tipo_comprobante': idTipoComprobante,
      'numero_establecimiento': numeroEstablecimiento,
      'numero_punto_venta': numeroPuntoVenta,
      'secuencia': secuencia,
      'nombre_comercial': nombreComercial,
      'direccion': direccion,
      'estado': estado,
    };
  }

  PuntosVentasModel copyWith({
    int? id,
    int? idUsuario,
    int? idTipoComprobante,
    int? numeroEstablecimiento,
    int? numeroPuntoVenta,
    int? secuencia,
    String? nombreComercial,
    String? direccion,
    String? extensionLogo,
    String? logo,
    int? estado,
  }) {
    return PuntosVentasModel(
      id: id ?? this.id,
      idUsuario: idUsuario ?? this.idUsuario,
      idTipoComprobante: idTipoComprobante ?? this.idTipoComprobante,
      numeroEstablecimiento:
          numeroEstablecimiento ?? this.numeroEstablecimiento,
      numeroPuntoVenta: numeroPuntoVenta ?? this.numeroPuntoVenta,
      secuencia: secuencia ?? this.secuencia,
      nombreComercial: nombreComercial ?? this.nombreComercial,
      direccion: direccion ?? this.direccion,
      extensionLogo: extensionLogo ?? this.extensionLogo,
      logo: logo ?? this.logo,
      estado: estado ?? this.estado,
    );
  }
}
