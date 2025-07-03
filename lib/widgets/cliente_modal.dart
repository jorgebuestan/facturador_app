import 'package:flutter/material.dart';
import '../helpers/DatabaseHelper.dart';
import '../models/cliente.dart';

class ClienteModal extends StatefulWidget {
  @override
  _ClienteModalState createState() => _ClienteModalState();
}

class _ClienteModalState extends State<ClienteModal> {
  List<Cliente> clientes = [];
  List<Cliente> filtrados = [];
  bool isLoading = true;
  TextEditingController _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarClientes();
    _busquedaController.addListener(() {
      filtrarClientes(_busquedaController.text);
    });
  }

  void cargarClientes() async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> result = await db.query('clientes');

    final lista = result.map((c) => Cliente.fromMap(c)).toList();

    setState(() {
      clientes = lista;
      filtrados = lista;
      isLoading = false;
    });
  }

  void filtrarClientes(String query) {
    final q = query.toLowerCase();
    setState(() {
      filtrados = clientes.where((c) {
        return (c.nombre.toLowerCase() + ' ' + (c.apellido?.toLowerCase() ?? '')).contains(q) ||
       (c.razonSocial?.toLowerCase() ?? '').contains(q) ||
       (c.ruc.toLowerCase()).contains(q) ||
       (c.direccion.toLowerCase()).contains(q);
      }).toList();
    });
  }

  @override
 Widget build(BuildContext context) {
  final alturaPantalla = MediaQuery.of(context).size.height;

  return AlertDialog(
    title: Text("Seleccionar Cliente"),
    content: isLoading
        ? Center(child: CircularProgressIndicator())
        : SizedBox(
            width: double.maxFinite,
            height: alturaPantalla * 0.6, // Limita la altura del modal
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: TextField(
                    controller: _busquedaController,
                    decoration: InputDecoration(
                      hintText: "Buscar por nombre, RUC o dirección",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtrados.length,
                    itemBuilder: (_, index) {
                      final c = filtrados[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Text(
                            c.razonSocial?.isNotEmpty == true
                                ? c.razonSocial!
                                : "${c.nombre} ${c.apellido ?? ''}".trim(),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("${c.ruc} - ${c.direccion}"),
                          onTap: () => Navigator.pop(context, c),
                        ),
                      );
                    }
                  ),
                ),
              ],
            ),
          ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancelar")),
    ],
  );
}
}
