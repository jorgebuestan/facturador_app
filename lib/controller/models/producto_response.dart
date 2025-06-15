import 'package:equatable/equatable.dart';

class ProductosModel extends Equatable {
  final int id;
  final int idUsuario;
  final int idTipoProducto;
  final String descripcion;
  final String codigo;
  final double precio;
  final int idCantidadIva;
  final double totalIva;
  final double precioTotal;
  final int estado;

  ProductosModel({
    required this.id,
    required this.idUsuario,
    required this.idTipoProducto,
    required this.descripcion,
    required this.codigo,
    required this.precio,
    required this.idCantidadIva,
    required this.totalIva,
    required this.precioTotal,
    required this.estado,
  });

  factory ProductosModel.fromJson(Map<String, dynamic> json) {
    return ProductosModel(
      id: json['id'] as int,
      idUsuario: json['id_usuario'] as int,
      idTipoProducto: json['id_tipo_producto'] as int,
      descripcion: json['descripcion'] as String,
      codigo: json['codigo'] as String,
      precio: (json['precio'] as num).toDouble(),
      idCantidadIva: json['id_cantidad_iva'] as int,
      totalIva: (json['total_iva'] as num).toDouble(),
      precioTotal: (json['precio_total'] as num).toDouble(),
      estado: json['estado'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario': idUsuario,
      'id_tipo_producto': idTipoProducto,
      'descripcion': descripcion,
      'codigo': codigo,
      'precio': precio,
      'id_cantidad_iva': idCantidadIva,
      'total_iva': totalIva,
      'precio_total': precioTotal,
      'estado': estado,
    };
  }

  @override
  List<Object> get props => [
    id,
    idUsuario,
    idTipoProducto,
    descripcion,
    codigo,
    precio,
    idCantidadIva,
    totalIva,
    precioTotal,
    estado,
  ];
}
