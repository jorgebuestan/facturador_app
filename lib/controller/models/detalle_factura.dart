import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/constant/iva_option.dart';
import 'package:facturador_app/controller/models/producto_response.dart';

class DetalleFacturaItems extends Equatable {
  final ProductosModel producto;
  final IvaOption ivaOption;
  final double precioUnitario;
  final double cantidad;
  final double? descuento;
  final String? descripcionAdicional;

  DetalleFacturaItems({
    required this.producto,
    required this.ivaOption,
    required this.precioUnitario,
    this.cantidad = 1,
    this.descuento = 0.0,
    this.descripcionAdicional = '',
  });

  double get subtotal => double.parse(
    ((precioUnitario * cantidad) - (descuento ?? 0.0)).toStringAsFixed(2),
  );
  double get stotal =>
      double.parse(((precioUnitario * cantidad)).toStringAsFixed(2));

  double get ivaValue =>
      double.parse((subtotal * ivaOption.valor).toStringAsFixed(2));

  double get totalConIva =>
      double.parse(((subtotal) + ivaValue).toStringAsFixed(2));

  @override
  List<Object?> get props => [
    producto,
    ivaOption,
    cantidad,
    precioUnitario,
    descuento,
    descripcionAdicional,
  ];

  DetalleFacturaItems copyWith({
    ProductosModel? producto,
    IvaOption? ivaOption,
    double? precioUnitario,
    double? cantidad,
    double? descuento,
    String? descripcionAdicional,
  }) {
    return DetalleFacturaItems(
      producto: producto ?? this.producto,
      ivaOption: ivaOption ?? this.ivaOption,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      cantidad: cantidad ?? this.cantidad,
      descuento: descuento ?? this.descuento,
      descripcionAdicional: descripcionAdicional ?? this.descripcionAdicional,
    );
  }
}
