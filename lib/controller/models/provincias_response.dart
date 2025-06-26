import 'package:equatable/equatable.dart';

class ProvinciasModel extends Equatable {
  final int id;
  final String nombre;
  final String estado;

  ProvinciasModel({
    required this.id,
    required this.nombre,
    required this.estado,
  });

  @override
  List<Object?> get props => [id, nombre, estado];

  factory ProvinciasModel.fromJson(Map<String, dynamic> json) {
    return ProvinciasModel(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      estado: json['estado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nombre': nombre, 'estado': estado};
  }

  ProvinciasModel copyWith({int? id, String? nombre, String? estado}) {
    return ProvinciasModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      estado: estado ?? this.estado,
    );
  }
}
