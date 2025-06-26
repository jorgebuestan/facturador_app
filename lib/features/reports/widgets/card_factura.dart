import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:flutter/material.dart';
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
  void _mostrarDetalleFactura(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Detalle de la Factura'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Factura No: ${factura.numeroEstablecimiento}-${factura.numeroPuntoVenta}-${factura.secuencia}',
              ),
              Text('Total: \$${factura.totalCobrar}'),
              // Agregar más detalles según sea necesario
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }
}
