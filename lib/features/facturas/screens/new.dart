import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/constant/iva_option.dart';
import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/formaPago_repository.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateInvoiceScreen extends StatelessWidget {
  const CreateInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => FacturaBloc(
            clienteRepository: context.read<ClienteRepository>(),
            puntosventasRepository: context.read<PuntosVentasRepository>(),
            productosRepository: context.read<ProductosRepository>(),
            formasPagoRepository: context.read<FormasPagoRepository>(),
            authBloc: context.read<AuthBloc>(),
          )..add(CargaDatosFactura()),
      child: Scaffold(
        // backgroundColor: const Color(0xFFE4E7EB),
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            'Create Invoice',
            style: TextStyle(color: Color(0xFF00D3B6)),
          ),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: BlocBuilder<FacturaBloc, FacturaState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.ltr,
                children: [
                  _buildDetailsCard(state),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => {},
                        child: const Text(
                          'add items',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        const SizedBox(height: 12),
                        _buildItemsCard(),
                        const SizedBox(height: 12),
                        _buildItemsCard(),
                        const SizedBox(height: 12),
                        _buildItemsCard(),
                        const SizedBox(height: 12),
                        _buildItemsCard(),
                        const Spacer(),
                        _buildTotalSection(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  _buildButtons(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsCard(FacturaState state) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Invoice No', style: TextStyle(color: Colors.grey)),
                const Text(
                  '-123443356',
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.clienteSeleccionado?.nombres ??
                      'Cliente no seleccionado',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Dirección', style: TextStyle(color: Colors.grey)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: const [
                Text('Invoice Date', style: TextStyle(color: Colors.grey)),
                Text(
                  'Jun 13, 2025',
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    List<DetalleFacturaItems> items = [
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 10,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 1',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 10,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 20,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 2',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 20,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 30,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 3',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 30,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
    ];
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children:
              items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'QTY: ${item.cantidad} x ${item.producto.precio}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        '₹${item.totalConIva.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildTotalSection() {
    //genera el ejemplo de List<DetalleFacturaItems> items
    List<DetalleFacturaItems> items = [
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 10,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 1',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 10,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 20,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 2',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 20,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
      DetalleFacturaItems(
        producto: ProductosModel(
          id: 1,
          precio: 30,
          idUsuario: 1,
          idTipoProducto: 1,
          descripcion: 'Producto 3',
          codigo: '',
          idCantidadIva: 1,
          totalIva: 1,
          precioTotal: 30,
          estado: 1,
        ),
        cantidad: 2,
        ivaOption: IvaOption(valor: 0.12, id: 1, codigo: '', descripcion: ''),
        precioUnitario: 10,
      ),
    ];
    double subtotal = items.fold(0, (sum, item) => sum + item.totalConIva);
    double iva = items.fold(
      0,
      (sum, item) => sum + item.totalConIva * item.ivaOption.valor,
    );
    double total = subtotal + iva;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sub Total', style: TextStyle(fontSize: 16)),
              Text(
                '₹${subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Tax', style: TextStyle(fontSize: 16)),
              Text(
                '₹${iva.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '₹${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Create'),
          ),
        ),
      ],
    );
  }
}



/*


  Widget _buildItemsCard(List<DetalleFacturaItems> items) {
    return CustomContainerWidget(
      titleContainer: 'Productos de la Factura',
      child: Column(
        children:
            items.isEmpty
                ? [
                  const Text(
                    'No hay productos agregados',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ]
                : items.map((item) {
                  return CardItems(
                    key: Key(item.producto.id.toString()),
                    items: item,
                    // item: item,
                  );
                }).toList(),
      ),
    );
  }

  Widget _buildTotalSection(List<DetalleFacturaItems> items) {
    double subtotal = items.fold(0, (sum, item) => sum + item.totalConIva);
    double iva = items.fold(
      0,
      (sum, item) => sum + item.totalConIva * item.ivaOption.valor,
    );
    double total = subtotal + iva;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sub Total', style: TextStyle(fontSize: 16)),
              Text(
                '\$ ${subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Tax', style: TextStyle(fontSize: 16)),
              Text(
                '\$ ${iva.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context, FacturaState state) {
    final isLoading = state.status == FacturaStatus.saving;
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  context.read<FacturaBloc>().add(
                    GuardarFactura('Factura Prueba'),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Generar Factura'),
              ),
            ),
          ],
        );
  }
}

class CardItems extends StatelessWidget {
  final DetalleFacturaItems items;
  const CardItems({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cantd: ${items.cantidad} x ${items.producto.precio}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    '\$ ${items.totalConIva.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  */
  
  
