// // Pantalla principal de clientes

// import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
// import 'package:facturador_app/app/blocs/generic_state/data_state.dart';
// import 'package:facturador_app/app/shared/widgets/custom_bloc_builder.dart';
// import 'package:facturador_app/controller/models/cliente_response.dart';
// import 'package:facturador_app/controller/repositories/cliente_repository.dart';
// import 'package:facturador_app/features/clientes/bloc/clientes_bloc.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// class ClientListScreen extends StatefulWidget {
//   const ClientListScreen({super.key});

//   @override
//   State<ClientListScreen> createState() => _ClientListScreenState();
// }

// class _ClientListScreenState extends State<ClientListScreen> {
//   bool _showEliminados = false;
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create:
//           (context) => ClientesBloc(
//             clienteRepository: context.read<ClienteRepository>(),
//             authBloc: context.read<AuthBloc>(),
//           )..add(CargarClientes()),
//       child: Builder(
//         builder:
//             (context) => Scaffold(
//               body: BlocListener<ClientesBloc, DataState<ClienteModel>>(
//                 listener: (context, state) {
//                   if (state is DataSuccessAction<ClienteModel>) {
//                     ScaffoldMessenger.of(context)
//                       ..hideCurrentSnackBar()
//                       ..showSnackBar(
//                         SnackBar(
//                           content: Text(state.message),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                   } else if (state is DataError<ClienteModel>) {
//                     ScaffoldMessenger.of(context)
//                       ..hideCurrentSnackBar()
//                       ..showSnackBar(
//                         SnackBar(
//                           content: Text('Error: ${state.message}'),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                   }
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.fromLTRB(
//                     0,
//                     0,
//                     0,
//                     MediaQuery.of(context).viewInsets.bottom + 16,
//                   ),
//                   child: EnhancedGenericBlocDataViewer<
//                     ClientesBloc,
//                     DataState<ClienteModel>,
//                     ClienteModel
//                   >(
//                     headerWidget: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         children: [
//                           TextField(
//                             focusNode: FocusNode(),
//                             decoration: InputDecoration(
//                               labelText: 'Buscar clientes',
//                               prefixIcon: Icon(Icons.search),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10.0),
//                               ),
//                             ),
//                             onChanged: (value) {
//                               context.read<ClientesBloc>().add(
//                                 BuscarClientesLocal(value),
//                               );
//                             },
//                           ),
//                           Row(
//                             children: [
//                               Switch(
//                                 value: _showEliminados,
//                                 activeColor: Color(0xFFFF9600),
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _showEliminados = value;
//                                     context.read<ClientesBloc>().add(
//                                       CargarClientes(
//                                         showEliminados: _showEliminados,
//                                       ),
//                                     );
//                                   });
//                                 },
//                               ),
//                               SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   "Mostrar clientes eliminados",
//                                   style: TextStyle(
//                                     color: Color(0xFF090452),
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     onRefresh: (context) async {},
//                     // --- Pasando el BOTÓN DE ACCIÓN ---
//                     floatingActionButton: FloatingActionButton(
//                       onPressed: () {
//                         /* Lógica para añadir un nuevo producto */
//                       },
//                       child: const Icon(Icons.add),
//                     ),

//                     successBuilder: (context, clientes) {
//                       // La UI para la lista de productos es diferente a la de clientes,
//                       // y la definimos aquí.
//                       return ListView.builder(
//                         itemCount: clientes.length,
//                         itemBuilder: (context, index) {
//                           final cliente = clientes[index];
//                           return CardItemWidget(
//                             cliente: cliente,
//                             onEdit: () {
//                               // Lógica para editar el cliente
//                             },
//                             onDelete: () {
//                               // Lógica para eliminar el cliente
//                             },
//                           );
//                         },
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ),
//       ),
//     );
//   }
// }

// void _confirmarRecuperarEliminar(
//   BuildContext context,
//   String title,
//   String message,
//   VoidCallback onAccept,
// ) {
//   showDialog(
//     context: context,
//     builder:
//         (ctx) => Dialog(
//           backgroundColor: Colors.white,
//           child: Container(
//             width: double.infinity,
//             constraints: BoxConstraints(
//               maxHeight: MediaQuery.of(context).size.height * 0.4,
//             ),
//             padding: EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.warning, color: Colors.orange, size: 48),
//                 SizedBox(height: 16),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: Colors.orange[800],
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 Text(message, style: TextStyle(fontSize: 16)),
//                 SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     ElevatedButton(
//                       onPressed: () {
//                         Navigator.pop(ctx);
//                       },
//                       style: ElevatedButton.styleFrom(
//                         foregroundColor: Colors.white,
//                         backgroundColor: Colors.grey[600],
//                         padding: EdgeInsets.symmetric(
//                           vertical: 10,
//                           horizontal: 20,
//                         ),
//                       ),
//                       child: Text("Cancelar"),
//                     ),
//                     ElevatedButton(
//                       onPressed: () {
//                         Navigator.pop(ctx);
//                         onAccept();
//                       },
//                       style: ElevatedButton.styleFrom(
//                         foregroundColor: Colors.white,
//                         backgroundColor: Color(0xFFFF9600),
//                         padding: EdgeInsets.symmetric(
//                           vertical: 10,
//                           horizontal: 20,
//                         ),
//                       ),
//                       child: Text("Aceptar"),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//   );
// }

// class CardItemWidget extends StatelessWidget {
//   final ClienteModel cliente;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;

//   CardItemWidget({
//     super.key,
//     required this.cliente,
//     required this.onEdit,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final ruc = cliente.documento;
//     final tipoDocumento =
//         cliente.idTipoDocumento == 2
//             ? 'RUC'
//             : cliente.idTipoDocumento == 3
//             ? 'Pasaporte'
//             : 'Cédula';

//     final nombre =
//         cliente.idTipoDocumento == 2
//             ? cliente.razonSocial ?? 'Sin razón social'
//             : '${cliente.nombres ?? ''} ${cliente.apellidos ?? ''}'.trim();

//     final email = cliente.email ?? 'Sin email';
//     final telefono = cliente.telefono ?? 'Sin teléfono';
//     final direccion = cliente.direccion ?? 'Sin dirección';
//     final estado = cliente.estado == 0 ? false : true;
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
//       elevation: 3,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Column(
//                     children: [
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           nombre,
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           '$tipoDocumento: $ruc',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 estado
//                     ? Row(
//                       children: [
//                         IconButton(
//                           icon: Icon(Icons.edit, color: Colors.blue),
//                           onPressed: () => {},
//                         ),
//                         IconButton(
//                           icon: Icon(Icons.delete, color: Colors.red),
//                           onPressed:
//                               () => {
//                                 _confirmarRecuperarEliminar(
//                                   context,
//                                   'Recuperar cliente',
//                                   '¿Está seguro de que desea eliminar este cliente?',
//                                   () {
//                                     context.read<ClientesBloc>().add(
//                                       ActualizarEstadoCliente(
//                                         cliente.documento,
//                                         1, // Estado 1 para activo
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               },
//                         ),
//                       ],
//                     )
//                     : IconButton(
//                       icon: Icon(Icons.replay_outlined, color: Colors.grey),
//                       onPressed:
//                           () => {
//                             _confirmarRecuperarEliminar(
//                               context,
//                               'Recuperar cliente',
//                               '¿Está seguro de que desea recuperar este cliente?',
//                               () {
//                                 context.read<ClientesBloc>().add(
//                                   ActualizarEstadoCliente(cliente.documento, 0),
//                                 );
//                               },
//                             ),
//                           },
//                     ),
//               ],
//             ),
//             SizedBox(height: 8),
//             email.isNotEmpty
//                 ? Row(
//                   children: [
//                     Icon(Icons.email, size: 16, color: Colors.grey),
//                     SizedBox(width: 8),
//                     Expanded(child: Text(email)),
//                   ],
//                 )
//                 : SizedBox.shrink(),

//             SizedBox(height: 4),

//             telefono.isNotEmpty
//                 ? Row(
//                   children: [
//                     Icon(Icons.phone, size: 16, color: Colors.grey),
//                     SizedBox(width: 8),
//                     Text(telefono),
//                   ],
//                 )
//                 : SizedBox.shrink(),
//             SizedBox(height: 4),
//             direccion.isNotEmpty
//                 ? Row(
//                   children: [
//                     Icon(Icons.location_on, size: 16, color: Colors.grey),
//                     SizedBox(width: 8),
//                     Expanded(child: Text(direccion)),
//                   ],
//                 )
//                 : SizedBox.shrink(),
//           ],
//         ),
//       ),
//     );
//   }
// }
