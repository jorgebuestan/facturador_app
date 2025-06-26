import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ItemFacturaCard extends StatelessWidget {
  final FacturaListadoModel factura;
  final bool isEmitida;

  const ItemFacturaCard({
    super.key,
    required this.factura,
    this.isEmitida = false,
  });

  @override
  Widget build(BuildContext context) {
    final secuencial =
        '${factura.numeroEstablecimiento}-${factura.numeroPuntoVenta}-${factura.secuencia}';
    final razonSocial =
        (factura.cliente.idTipoDocumento == 1
            ? '${factura.cliente.nombres} ${factura.cliente.apellidos}'
            : factura.cliente.razonSocial!);
    final date = (factura.fechaFactura.toString());
    final total = (factura.totalCobrar.toString());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () {
          isEmitida ? _mostrarDetalleFactura(context) : () => {};
        },
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: 4,
              height: 100,
              decoration: BoxDecoration(
                color: getLineColor(),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            secuencial,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            razonSocial,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 14),
                              const SizedBox(width: 4),
                              Text(date, style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: getStatusColor(),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              getStatusText(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            '\$$total',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          factura.idEstadoDocumento == 4 && !isEmitida
                              ? GestureDetector(
                                onTap: () {
                                  context.push(
                                    '/reportes/factura/ride',
                                    extra: factura,
                                  );
                                },
                                child: Text(
                                  'Ver RIDE',
                                  style: const TextStyle(color: Colors.blue),
                                ),
                              )
                              : const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color getStatusColor() {
    final status = (factura.idEstadoDocumento);
    switch (status) {
      case 1:
        return Colors.orange;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.blue;
      case 4:
        return Colors.green;
      case 5:
        return Colors.red;
      case 6:
        return Colors.red;
      case 7:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    final status = (factura.idEstadoDocumento);
    switch (status) {
      case 1:
        return 'Pendiente';
      case 2:
        return 'En Proceso';
      case 3:
        return 'Enviada';
      case 4:
        return 'Aprobada';
      case 5:
        return 'Devuelta';
      case 6:
        return 'Rechazada';
      case 7:
        return 'Anulada';
      default:
        return 'Desconocido';
    }
  }

  Color getLineColor() {
    return getStatusColor();
  }

  // showDialog para mostrar detalle de la factura
  Future<void> _mostrarDetalleFactura(BuildContext context) async {
    try {
      final AuthBloc authBloc = context.read<AuthBloc>();
      final FacturaRepository facturaRepository =
          context.read<FacturaRepository>();

      final authState = authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';

      final response = await facturaRepository.obtenerDetalleFactura(
        ruc: ruc,
        numeroEstablecimiento: factura.numeroEstablecimiento,
        numeroPuntoVenta: factura.numeroPuntoVenta,
        secuencia: factura.secuencia,
      );
      final razonSocial =
          (factura.cliente.idTipoDocumento == 1
              ? '${factura.cliente.nombres} ${factura.cliente.apellidos}'
              : factura.cliente.razonSocial!);

      List<Map<String, dynamic>> detalles = List<Map<String, dynamic>>.from(
        response['0'] ?? [],
      );
      if (detalles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se encontraron detalles para esta factura'),
          ),
        );
        return;
      }

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (context) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
            maxChildSize: 0.95,
            minChildSize: 0.2,
            builder: (context, scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Factura No: ${factura.numeroEstablecimiento}-${factura.numeroPuntoVenta}-${factura.secuencia}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    buildRow('Fecha:', factura.fechaFactura.toString()),
                    buildRow('Cliente:', razonSocial),
                    buildRow('RUC:', factura.cliente.documento),
                    const Divider(color: Colors.black),
                    Text(
                      'Detalles de la Factura:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: detalles.length,
                      separatorBuilder: (_, __) => Divider(),
                      itemBuilder: (context, index) {
                        final detalle = detalles[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildRow('Producto:', detalle['producto'] ?? 'N/A'),
                            buildRow(
                              'Cantidad:',
                              detalle['cantidad_producto']?.toString() ?? '0',
                            ),
                            buildRow(
                              'Precio:',
                              detalle['precio_individual']?.toString() ?? '0',
                            ),
                          ],
                        );
                      },
                    ),
                    const Divider(color: Colors.black),
                    buildRow(
                      'Subtotal:',
                      response['message']['subtotal'].toString(),
                      isBold: true,
                    ),

                    buildRow(
                      'Descuento:',
                      response['message']['descuento'].toStringAsFixed(2),
                      isBold: true,
                    ),
                    buildRow(
                      'IVA:',
                      response['message']['total_iva'].toString(),
                      isBold: true,
                    ),
                    buildRow(
                      'Total:',
                      response['message']['total_cobrar'].toString(),
                      isBold: true,
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.center,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cerrar'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al obtener el detalle de la factura: $e'),
        ),
      );
    }
  }

  Widget buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: Text(
              value,
              style: TextStyle(fontSize: 15),

              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
