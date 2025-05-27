
class Producto {
  final String codigo;
  final String descripcion;
  double cantidad;
  double precio;
  double descuento;
  int idCantidadIva;
  double porcentajeIva;

  Producto({
    required this.codigo,
    required this.descripcion,
    this.cantidad = 1,
    required this.precio,
    this.descuento = 0.0,
    required this.idCantidadIva,
    required this.porcentajeIva,
  });

  double get subtotal => precio * cantidad;
  double get valorDescontado => subtotal - descuento;
  //double get valorIva => valorDescontado * porcentajeIva;
  //double get totalConIva => valorDescontado + valorIva;

  double redondear(double valor) => double.parse(valor.toStringAsFixed(2)); 
  double get valorIva => redondear(precio * cantidad * porcentajeIva); 
  double get totalConIva => redondear(precio * cantidad + valorIva - descuento);

  Producto copyWith({
    String? codigo,
    String? descripcion,
    double? cantidad,
    double? precio,
    double? descuento,
    int? idCantidadIva,
    double? porcentajeIva,
  }) {
    return Producto(
      codigo: codigo ?? this.codigo,
      descripcion: descripcion ?? this.descripcion,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
      descuento: descuento ?? this.descuento,
      idCantidadIva: idCantidadIva ?? this.idCantidadIva,
      porcentajeIva: porcentajeIva ?? this.porcentajeIva,
    );
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      codigo: map['codigo'].toString(),
      descripcion: map['descripcion'] ?? '',
      precio: double.tryParse(map['precio']?.toString() ?? '0') ?? 0,
      cantidad: double.tryParse(map['cantidad']?.toString() ?? '1') ?? 1,
      descuento: double.tryParse(map['descuento']?.toString() ?? '0') ?? 0,
      idCantidadIva: map['id_cantidad_iva'] ?? 1,
      porcentajeIva: double.tryParse(map['valor_iva']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'codigo': codigo,
    'descripcion': descripcion,
    'cantidad': cantidad,
    'precio': precio,
    'descuento': descuento,
    'id_cantidad_iva': idCantidadIva,
    'valor_iva': porcentajeIva,
  };
}
