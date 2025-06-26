import 'package:equatable/equatable.dart';

class EstablecimientoModel extends Equatable {
  final int id;
  final int idUsuario;
  final int numeroEstablecimiento;
  final String nombreComercial;
  final int idActividadEconomica;
  final int idProvincia;
  final int idCanton;
  final String? direccion;
  final String? telefono1;
  final String? telefono2;
  final String? email;
  final int estado; // 0 para activo, 1 para eliminado

  EstablecimientoModel({
    required this.id,
    required this.idUsuario,
    required this.numeroEstablecimiento,
    required this.nombreComercial,
    required this.idActividadEconomica,
    required this.idProvincia,
    required this.idCanton,
    required this.estado,
    this.direccion,
    this.telefono1,
    this.telefono2,
    this.email,
  });

  factory EstablecimientoModel.fromJson(Map<String, dynamic> json) {
    return EstablecimientoModel(
      id: json['id'],
      idUsuario: json['id_usuario'],
      numeroEstablecimiento: json['numero_establecimiento'],
      nombreComercial: json['nombre_comercial'],
      idActividadEconomica: json['id_actividad_economica'],
      idProvincia: json['id_provincia'],
      idCanton: json['id_canton'],
      estado: json['estado'],
      direccion: json['direccion'],
      telefono1: json['telefono1'],
      telefono2: json['telefono2'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario': idUsuario,
      'numero_establecimiento': numeroEstablecimiento,
      'nombre_comercial': nombreComercial,
      'id_actividad_economica': idActividadEconomica,
      'id_provincia': idProvincia,
      'id_canton': idCanton,
      'estado': estado,
      'direccion': direccion,
    };
  }

  @override
  List<Object?> get props => [
    id,
    idUsuario,
    numeroEstablecimiento,
    nombreComercial,
    idActividadEconomica,
    idProvincia,
    idCanton,
    direccion,
    telefono1,
    telefono2,
    email,
    estado,
  ];

  EstablecimientoModel copyWith({
    int? id,
    int? idUsuario,
    int? numeroEstablecimiento,
    String? nombreComercial,
    int? idActividadEconomica,
    int? idProvincia,
    int? idCanton,
    String? direccion,
    int? estado,
    String? telefono1,
    String? telefono2,
    String? email,
  }) {
    return EstablecimientoModel(
      id: id ?? this.id,
      idUsuario: idUsuario ?? this.idUsuario,
      numeroEstablecimiento:
          numeroEstablecimiento ?? this.numeroEstablecimiento,
      nombreComercial: nombreComercial ?? this.nombreComercial,
      idActividadEconomica: idActividadEconomica ?? this.idActividadEconomica,
      idProvincia: idProvincia ?? this.idProvincia,
      idCanton: idCanton ?? this.idCanton,
      direccion: direccion ?? this.direccion,
      estado: estado ?? this.estado,
      telefono1: telefono1 ?? this.telefono1,
      telefono2: telefono2 ?? this.telefono2,
      email: email ?? this.email,
    );
  }
}
