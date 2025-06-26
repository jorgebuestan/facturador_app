import 'package:equatable/equatable.dart';

class ActividadesEconModel extends Equatable {
  final int id;
  final String codigo;
  final String descripcion;

  ActividadesEconModel({
    required this.id,
    required this.codigo,
    required this.descripcion,
  });

  @override
  List<Object?> get props => [id, codigo, descripcion];

  factory ActividadesEconModel.fromJson(Map<String, dynamic> json) {
    return ActividadesEconModel(
      id: json['id'] ?? 0,
      codigo: json['codigo'] ?? '',
      descripcion: json['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'codigo': codigo, 'descripcion': descripcion};
  }

  ActividadesEconModel copyWith({
    int? id,
    String? codigo,
    String? descripcion,
  }) {
    return ActividadesEconModel(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      descripcion: descripcion ?? this.descripcion,
    );
  }
}
