class Cliente {
  final int id;
  final String ruc;
  final String nombre;
  final String? apellido;
  final String direccion;
  final String email;
  final String? razonSocial;

  Cliente({
    required this.id,
    required this.ruc,
    required this.nombre,
    this.apellido,
    required this.direccion,
    required this.email,
    this.razonSocial,
  });

  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        id: map['id'],
        ruc: map['documento'] ?? '',
        nombre: map['nombres'] ?? '',
        apellido: map['apellidos'],
        razonSocial: map['razon_social'],
        direccion: map['direccion'] ?? '',
        email: map['email'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ruc': ruc,
        'nombre': nombre,
        'apellido': apellido,
        'razon_social': razonSocial,
        'direccion': direccion,
        'email': email,
      };
}
