class Cliente {
  final String ruc;
  final String nombre;
  final String direccion;
  final String email;

  Cliente({required this.ruc, required this.nombre, required this.direccion, required this.email});

  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        ruc: map['documento'] ?? '',
        nombre: map['nombres'] ?? map['razon_social'] ?? '',
        direccion: map['direccion'] ?? '',
        email: map['email'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'ruc': ruc,
        'nombre': nombre,
        'direccion': direccion,
        'email': email,
      };
}
