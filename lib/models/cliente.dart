class Cliente {
  final int id;
  final String ruc;           // viene como "documento" en la API
  final String nombre;        // "nombres"
  final String? apellido;     // "apellidos"
  final String direccion;     // puede venir null -> lo dejamos en ''
  final String email;         // puede venir null -> ''
  final String? razonSocial;  // puede venir null

  Cliente({
    required this.id,
    required this.ruc,
    required this.nombre,
    this.apellido,
    required this.direccion,
    required this.email,
    this.razonSocial,
  });

  /// Desde la API (tu payload de ejemplo)
  factory Cliente.fromApi(Map<String, dynamic> m) => Cliente(
        id: int.tryParse('${m['id'] ?? 0}') ?? 0,
        ruc: (m['documento'] ?? '').toString(),
        nombre: (m['nombres'] ?? '').toString(),
        apellido: (m['apellidos']?.toString().trim().isEmpty ?? true)
            ? null
            : m['apellidos'].toString(),
        razonSocial: (m['razon_social']?.toString().trim().isEmpty ?? true)
            ? null
            : m['razon_social'].toString(),
        direccion: (m['direccion'] ?? '').toString(),
        email: (m['email'] ?? '').toString(),
      );

  /// Si en algún sitio sigues guardando mapas locales
  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        id: map['id'] as int,
        ruc: (map['documento'] ?? map['ruc'] ?? '').toString(),
        nombre: (map['nombres'] ?? map['nombre'] ?? '').toString(),
        apellido: map['apellidos']?.toString(),
        razonSocial: map['razon_social']?.toString(),
        direccion: (map['direccion'] ?? '').toString(),
        email: (map['email'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'documento': ruc,
        'nombres': nombre,
        'apellidos': apellido,
        'razon_social': razonSocial,
        'direccion': direccion,
        'email': email,
      };
}