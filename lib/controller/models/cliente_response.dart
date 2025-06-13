import 'package:equatable/equatable.dart';

class Cliente extends Equatable {
  final int id;
  final int idUsuario;
  final int idTipoDocumento;
  final String documento;
  final String? nombres;
  final String? apellidos;
  final String? razonSocial;
  final String? direccion;
  final String? telefono;
  final String? email;
  final int estado;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Cliente({
    required this.id,
    required this.idUsuario,
    required this.idTipoDocumento,
    required this.documento,
    this.nombres,
    this.apellidos,
    this.razonSocial,
    this.direccion,
    this.telefono,
    this.email,
    required this.estado,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    idUsuario,
    idTipoDocumento,
    documento,
    nombres,
    apellidos,
    razonSocial,
    direccion,
    telefono,
    email,
    estado,
    createdAt,
    updatedAt,
  ];

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'] ?? 0,
      idUsuario: json['id_usuario'] ?? 0,
      idTipoDocumento: json['id_tipo_documento'] ?? 0,
      documento: json['documento'] ?? '',
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      razonSocial: json['razon_social'],
      direccion: json['direccion'],
      telefono: json['telefono'],
      email: json['email'],
      estado: json['estado'] ?? 1,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario': idUsuario,
      'id_tipo_documento': idTipoDocumento,
      'documento': documento,
      'nombres': nombres,
      'apellidos': apellidos,
      'razon_social': razonSocial,
      'direccion': direccion,
      'telefono': telefono,
      'email': email,
      'estado': estado,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Cliente copyWith({
    int? id,
    int? idUsuario,
    int? idTipoDocumento,
    String? documento,
    String? nombres,
    String? apellidos,
    String? razonSocial,
    String? direccion,
    String? telefono,
    String? email,
    int? estado,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Cliente(
      id: id ?? this.id,
      idUsuario: idUsuario ?? this.idUsuario,
      idTipoDocumento: idTipoDocumento ?? this.idTipoDocumento,
      documento: documento ?? this.documento,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      razonSocial: razonSocial ?? this.razonSocial,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      estado: estado ?? this.estado,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
