import 'package:flutter/material.dart';
import '../screens/syncScreen.dart'; // 👈 Importa la pantalla

class DrawerMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 100,
            child: DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF090452)),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/facplus_icon.png', height: 32),
                  SizedBox(height: 8),
                  Text('FacPlus', style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Perfil'),
            onTap: () {},
          ),
          ExpansionTile(
            leading: Icon(Icons.folder),
            title: Text('Registros'),
            children: [
              ListTile(
                leading: Icon(Icons.group),
                title: Text('Clientes'),
                onTap: () {},
              ),
              ListTile(
                leading: Icon(Icons.shopping_cart),
                title: Text('Productos'),
                onTap: () {},
              ),
              ListTile(
                leading: Icon(Icons.store),
                title: Text('Establecimientos'),
                onTap: () {},
              ),
              ListTile(
                leading: Icon(Icons.point_of_sale),
                title: Text('Puntos de Venta'),
                onTap: () {},
              ),
            ],
          ),
          ListTile(
            leading: Icon(Icons.receipt),
            title: Text('Facturas'),
            onTap: () {},
          ), 
          ListTile(
            leading: Icon(Icons.note),
            title: Text('Notas de Crédito'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.local_shipping),
            title: Text('Guías de remisión'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.bar_chart),
            title: Text('Reportes'),
            onTap: () {},
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.sync),
            title: Text('Sincronización'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => SyncScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Cerrar sesión'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
