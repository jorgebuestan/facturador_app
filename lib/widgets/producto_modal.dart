class Producto {
  final String codigo;
  final String descripcion;
  double precio;
  double cantidad;
  final double iva;

  Producto({
    required this.codigo,
    required this.descripcion,
    required this.precio,
    required this.cantidad,
    required this.iva,
  });

  Map<String, dynamic> toJson() => {
    'codigo': codigo,
    'descripcion': descripcion,
    'precio': precio,
    'cantidad': cantidad,
    'iva': iva,
  };

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
    codigo: json['codigo'],
    descripcion: json['descripcion'],
    precio: (json['precio'] as num).toDouble(),
    cantidad: (json['cantidad'] as num).toDouble(),
    iva: (json['iva'] as num).toDouble(),
  ); 
}