import 'package:equatable/equatable.dart';

class CantonesModel extends Equatable {
  final int id;
  final int idProvincia;
  final String nombre;
  final String estado;

  CantonesModel({
    required this.id,
    required this.idProvincia,
    required this.nombre,
    required this.estado,
  });

  @override
  List<Object?> get props => [id, idProvincia, nombre, estado];

  factory CantonesModel.fromJson(Map<String, dynamic> json) {
    return CantonesModel(
      id: json['id'] ?? 0,
      idProvincia: json['id_provincia'] ?? 0,
      nombre: json['nombre'] ?? '',
      estado: json['estado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_provincia': idProvincia,
      'nombre': nombre,
      'estado': estado,
    };
  }

  CantonesModel copyWith({
    int? id,
    int? idProvincia,
    String? nombre,
    String? estado,
  }) {
    return CantonesModel(
      id: id ?? this.id,
      idProvincia: idProvincia ?? this.idProvincia,
      nombre: nombre ?? this.nombre,
      estado: estado ?? this.estado,
    );
  }
}
