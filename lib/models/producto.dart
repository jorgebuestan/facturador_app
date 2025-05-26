class Producto {
  final String codigo;
  final String descripcion;
  double cantidad;
  double precio;
  double iva;

  Producto({
    required this.codigo,
    required this.descripcion,
    this.cantidad = 1,
    required this.precio,
    required this.iva,
  });

  factory Producto.fromMap(Map<String, dynamic> map) => Producto(
        codigo: map['id'].toString(),
        descripcion: map['descripcion'] ?? '',
        precio: double.tryParse(map['precio_total']?.toString() ?? '0') ?? 0,
        iva: double.tryParse(map['porcentaje_iva']?.toString() ?? '0') ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'codigo': codigo,
        'descripcion': descripcion,
        'cantidad': cantidad,
        'precio': precio,
        'iva': iva,
      };
}
