import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:flutter/material.dart';

class DetalleProductoFacturaWidget extends StatelessWidget {
  final DetalleFacturaItems item;
  const DetalleProductoFacturaWidget({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.producto.descripcion,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 16),
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  side: BorderSide(color: Colors.grey, width: 0.6),
                  minimumSize: Size(24, 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () {},
                child: Icon(Icons.remove),
              ),
              SizedBox(width: 8),
              Text('1'),
              SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  side: BorderSide(color: Colors.grey, width: 0.6),
                  minimumSize: Size(24, 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () {},
                child: Icon(Icons.add),
              ),
            ],
          ),
          SizedBox(width: 16),
          Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              side: BorderSide(color: Colors.grey, width: 0.6),
              minimumSize: Size(24, 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            onPressed: () {},
            child: Icon(Icons.delete, color: Colors.red, size: 16),
          ),
        ],
      ),
    );
  }
}
