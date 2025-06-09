// Pantalla principal de clientes

import 'package:flutter/material.dart';

class ClientListScreen extends StatefulWidget {
  @override
  _ClientListScreenState createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  List<Client> clients = [];
  List<Client> filteredClients = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Datos de prueba
    clients = [
      Client(
        id: '1',
        name: 'Juan Pérez',
        email: 'juan@example.com',
        phone: '555-1234',
        address: 'Calle Falsa 123',
        company: 'Tech Solutions',
      ),
      Client(
        id: '2',
        name: 'María García',
        email: 'maria@example.com',
        phone: '555-5678',
        address: 'Avenida Siempre Viva 456',
        company: 'Diseño Creativo',
      ),
      Client(
        id: '3',
        name: 'Carlos López',
        email: 'carlos@example.com',
        phone: '555-9012',
        address: 'Boulevard Los Olivos 789',
        company: 'Consultoría Integral',
      ),
      Client(
        id: '4',
        name: 'Ana Martínez',
        email: 'ana@example.com',
        phone: '555-3456',
        address: 'Calle Primavera 101',
        company: 'Marketing Digital',
      ),
      Client(
        id: '5',
        name: 'Luis Rodríguez',
        email: 'luis@example.com',
        phone: '555-7890',
        address: 'Avenida Central 202',
        company: 'Desarrollo Web',
      ),
    ];
    filteredClients = clients;
    searchController.addListener(_filterClients);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterClients() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredClients =
          clients.where((client) {
            return client.name.toLowerCase().contains(query) ||
                client.email.toLowerCase().contains(query) ||
                client.company.toLowerCase().contains(query);
          }).toList();
    });
  }

  void _deleteClient(String id) {
    setState(() {
      clients.removeWhere((client) => client.id == id);
      filteredClients = clients;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Cliente eliminado')));
  }

  void _editClient(Client client) {
    // Aquí iría la lógica para editar el cliente
    // Por ahora solo mostramos un diálogo
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Editar Cliente'),
            content: Text('Editar información de ${client.name}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Cambios guardados para ${client.name}'),
                    ),
                  );
                },
                child: Text('Guardar'),
              ),
            ],
          ),
    );
  }

  void _addNewClient() {
    // Aquí iría la lógica para agregar un nuevo cliente
    // Por ahora solo mostramos un diálogo
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Nuevo Cliente'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(decoration: InputDecoration(labelText: 'Nombre')),
                TextField(decoration: InputDecoration(labelText: 'Email')),
                TextField(decoration: InputDecoration(labelText: 'Teléfono')),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Nuevo cliente agregado')),
                  );
                },
                child: Text('Agregar'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista de Clientes'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _addNewClient,
            tooltip: 'Agregar cliente',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Buscar clientes',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
          ),
          Expanded(
            child:
                filteredClients.isEmpty
                    ? Center(
                      child: Text(
                        'No se encontraron clientes',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                    : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      itemCount: filteredClients.length,
                      itemBuilder: (context, index) {
                        final client = filteredClients[index];
                        return Card(
                          margin: EdgeInsets.symmetric(
                            vertical: 8.0,
                            horizontal: 8.0,
                          ),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      client.name,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () => _editClient(client),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed:
                                              () => _deleteClient(client.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(client.company),
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.email,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 8),
                                    Text(client.email),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 8),
                                    Text(client.phone),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 8),
                                    Text(client.address),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewClient,
        child: Icon(Icons.add),
        tooltip: 'Agregar cliente',
      ),
    );
  }
}

class Client {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String company;

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.company,
  });
}
