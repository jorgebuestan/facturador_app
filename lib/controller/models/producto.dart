class Producto {
  final int id;
  final String codigo;
  final String descripcion;
  double precio;
  double cantidad;
  double descuento;
  int idCantidadIva;
  double porcentajeIva;
  String? descripcionAdicional;

  Producto({
    required this.id,
    required this.codigo,
    required this.descripcion,
    this.cantidad = 1,
    required this.precio,
    this.descuento = 0.0,
    required this.idCantidadIva,
    required this.porcentajeIva,
    this.descripcionAdicional,
  });

  double get subtotal => precio * cantidad;

  double get valorIva =>
      double.parse((subtotal * porcentajeIva).toStringAsFixed(2));

  double get totalConIva =>
      double.parse(((subtotal - descuento) + valorIva).toStringAsFixed(2));

  Producto copyWith({
    int? id,
    String? codigo,
    String? descripcion,
    double? cantidad,
    double? precio,
    double? descuento,
    int? idCantidadIva,
    double? porcentajeIva,
    String? descripcionAdicional,
  }) {
    return Producto(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      descripcion: descripcion ?? this.descripcion,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
      descuento: descuento ?? this.descuento,
      idCantidadIva: idCantidadIva ?? this.idCantidadIva,
      porcentajeIva: porcentajeIva ?? this.porcentajeIva,
      descripcionAdicional: descripcionAdicional ?? this.descripcionAdicional,
    );
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] ?? 0,
      codigo: map['codigo'].toString(),
      descripcion: map['descripcion'] ?? '',
      precio: double.tryParse(map['precio']?.toString() ?? '0') ?? 0,
      cantidad: double.tryParse(map['cantidad']?.toString() ?? '1') ?? 1,
      descuento: double.tryParse(map['descuento']?.toString() ?? '0') ?? 0,
      idCantidadIva: map['id_cantidad_iva'] ?? 1,
      porcentajeIva: double.tryParse(map['valor_iva']?.toString() ?? '0') ?? 0,
      descripcionAdicional: map['descripcion_adicional']?.toString(),
    );
  } 

  Map<String, dynamic> toJsonApi() => {
    'id': id,
    'precio': precio,
    'cantidad': cantidad.toInt(),
    'descuento': descuento,
    'total_iva': valorIva,
    'precio_total': totalConIva,
    'descripcion_adicional': descripcionAdicional ?? '',
    'id_cantidad_iva': idCantidadIva,
  };
}
