import 'package:equatable/equatable.dart';

class FormasPagoModel extends Equatable {
  final int id;
  final String descripcion;
  final String codigo;

  FormasPagoModel({
    required this.id,
    required this.descripcion,
    required this.codigo,
  });

  @override
  List<Object?> get props => [id, descripcion, codigo];

  factory FormasPagoModel.fromJson(Map<String, dynamic> json) {
    return FormasPagoModel(
      id: json['id'] ?? 0,
      descripcion: json['descripcion'] ?? '',
      codigo: json['codigo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'descripcion': descripcion, 'codigo': codigo};
  }

  FormasPagoModel copyWith({int? id, String? descripcion, String? codigo}) {
    return FormasPagoModel(
      id: id ?? this.id,
      descripcion: descripcion ?? this.descripcion,
      codigo: codigo ?? this.codigo,
    );
  }
}
