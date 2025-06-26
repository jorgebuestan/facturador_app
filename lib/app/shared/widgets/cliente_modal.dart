import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/screens/helpers/DatabaseHelper.dart';
import '../../../controller/models/cliente.dart';

class ClienteModal extends StatefulWidget {
  @override
  _ClienteModalState createState() => _ClienteModalState();
}

class _ClienteModalState extends State<ClienteModal> {
  List<Cliente> clientes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    cargarClientes();
  }

  void cargarClientes() async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> result = await db.query('clientes');

    setState(() {
      clientes = result.map((c) => Cliente.fromMap(c)).toList();
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Seleccionar Cliente"),
      content:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: clientes.length,
                  itemBuilder: (_, index) {
                    final c = clientes[index];
                    return ListTile(
                      title: Text(c.nombre),
                      subtitle: Text("${c.ruc} - ${c.direccion}"),
                      onTap: () => context.pop(context),
                    );
                  },
                ),
              ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancelar"),
        ),
      ],
    );
  }
}
