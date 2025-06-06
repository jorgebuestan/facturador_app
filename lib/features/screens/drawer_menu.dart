import 'package:flutter/material.dart';
import 'syncScreen.dart';
import '../helpers/DatabaseHelper.dart';
import 'login_screen.dart';
import 'nuevo_registro_screen.dart';
import 'factura_screen.dart';
import 'listado_facturas.dart';
import 'dashboard_screen.dart';
import 'perfil_screen.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  Future<void> _logout(BuildContext context) async {
    final db = await DatabaseHelper.database;
    await db.delete('auth');
    await db.delete('user');

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dContext) => AlertDialog(
            title: Text("Cerrar sesión"),
            content: Text("¿Estás seguro que deseas cerrar sesión?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dContext).pop(),
                child: Text("Cancelar"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  Navigator.of(dContext).pop();
                  Navigator.of(context).pop();
                  await _logout(context);
                },
                child: Text("Cerrar sesión"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 95,
            child: DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF090452)),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('assets/images/facplus_icon.png', height: 32),
                  SizedBox(width: 8),
                  Text(
                    'FacPlus',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text(
              'Menú principal',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => DashboardScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text(
              'Perfil',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => PerfilScreen()));
            },
          ),
          ExpansionTile(
            leading: Icon(Icons.folder),
            title: Text(
              'Registros',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              ListTile(
                leading: Icon(Icons.group),
                title: Text(
                  'Clientes',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NuevoRegistroScreen(initialTab: 0),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.shopping_cart),
                title: Text(
                  'Productos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NuevoRegistroScreen(initialTab: 1),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.store),
                title: Text(
                  'Establecimientos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NuevoRegistroScreen(initialTab: 2),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.point_of_sale),
                title: Text(
                  'Puntos de Venta',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NuevoRegistroScreen(initialTab: 3),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.receipt_long),
            title: Text(
              'Facturas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              ListTile(
                leading: Icon(Icons.add),
                title: Text(
                  'Nueva factura',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => FacturaScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.list),
                title: Text(
                  'Ver emitidas',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ListadoFacturasScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ListTile(
            leading: Icon(Icons.note),
            title: Text(
              'Notas de Crédito',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.local_shipping),
            title: Text(
              'Guías de remisión',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.bar_chart),
            title: Text(
              'Reportes',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {},
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.sync),
            title: Text(
              'Sincronización',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => SyncScreen()));
            },
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text(
              'Cerrar sesión',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
