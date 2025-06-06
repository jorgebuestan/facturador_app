class Cliente {
  final int id;
  final String ruc;
  final String nombre;
  final String direccion;
  final String email;

  Cliente({required this.id, required this.ruc, required this.nombre, required this.direccion, required this.email});

  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        id: map['id'],
        ruc: map['documento'] ?? '',
        nombre: map['nombres'] ?? map['razon_social'] ?? '',
        direccion: map['direccion'] ?? '',
        email: map['email'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ruc': ruc,
        'nombre': nombre,
        'direccion': direccion,
        'email': email,
      };
}
