import 'package:flutter/material.dart';

class DrawerMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 100, // Altura reducida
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
                  Text(
                    'FacPlus',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.receipt_long),
            title: Text('Facturación'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.folder),
            title: Text('Registros'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Perfil'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Cerrar sesión'),
            onTap: () {
              Navigator.of(context).pop(); // Cierra drawer
              Navigator.of(context).pop(); // Vuelve al login
            },
          ),
        ],
      ),
    );
  }
}
