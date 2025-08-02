import 'package:flutter/material.dart';
import '../screens/syncScreen.dart';
import '../helpers/DatabaseHelper.dart';
import '../screens/login_screen.dart';
import '../screens/nuevo_registro_screen.dart';
import '../screens/factura_screen.dart'; 
import '../screens/listado_facturas.dart';
import '../screens/dashboard_screen.dart'; 
import '../screens/perfil_screen.dart';  
import '../helpers/auth_helper.dart';
import '../screens/notacredito_screen.dart'; 
import '../screens/listado_notascredito.dart';

class DrawerMenu extends StatefulWidget {
  const DrawerMenu({super.key});

  @override
  _DrawerMenuState createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  int transaccionesDisponibles = 0;

  @override
  void initState() {
    super.initState();
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    if (auth.isNotEmpty) {
      setState(() {
        transaccionesDisponibles = auth.first['transacciones_disponibles'] is int
            ? auth.first['transacciones_disponibles'] as int
            : int.tryParse(auth.first['transacciones_disponibles']?.toString() ?? '0') ?? 0;
      });
    }
  }

  void _mostrarDialogoBloqueado(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // evita cerrar al tocar fuera del cuadro
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text("Sin Transacciones"),
          ],
        ),
        content: Text(
          "No tienes transacciones disponibles para emitir facturas o notas de crédito.",
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cierra el diálogo
            },
            child: Text("Entendido"),
          ),
        ],
      );
    },
  );
}

  Future<void> _logout(BuildContext context) async {
    final db = await DatabaseHelper.database;
    await db.delete('auth');
    await db.delete('user');
    await db.delete('clientes');
    await db.delete('productos');
    await db.delete('establecimientos');
    await db.delete('puntos_venta');
    
    // 1. Obtener IDs de facturas con secuencia válida
    final facturasConSecuencia = await db.query(
      'facturas',
      columns: ['id'],
      where: 'secuencia IS NOT NULL AND TRIM(secuencia) != ""',
    );

    // 2. Extraer IDs a una lista
    final ids = facturasConSecuencia.map((row) => row['id'] as int).toList();

    // 3. Si hay IDs, eliminar los detalles correspondientes
    if (ids.isNotEmpty) {
      final placeholders = List.filled(ids.length, '?').join(', ');
      await db.delete(
        'facturas_detalle',
        where: 'id_factura IN ($placeholders)',
        whereArgs: ids,
      );
    }

    // 4. Luego eliminar las facturas
    await db.delete(
      'facturas',
      where: 'secuencia IS NOT NULL AND TRIM(secuencia) != ""',
    );

    await db.delete('notas_credito');
    await db.delete('notas_credito_detalle');
    await db.delete('guias_remision');
    await db.delete('guias_remision_detalle');

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dContext) => AlertDialog(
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
                  Text('FacPlus',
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
            title: Text('Menú principal', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => DashboardScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PerfilScreen(),
                ),
              );
            },
          ),
          ExpansionTile(
            leading: Icon(Icons.folder),
            title: Text('Registros', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: Icon(Icons.group),
                title: Text('Clientes', style: TextStyle(fontWeight: FontWeight.bold)),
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
                title: Text('Productos', style: TextStyle(fontWeight: FontWeight.bold)),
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
                title: Text('Establecimientos', style: TextStyle(fontWeight: FontWeight.bold)),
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
                title: Text('Puntos de Venta', style: TextStyle(fontWeight: FontWeight.bold)),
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
            title: Text('Facturas', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: Icon(Icons.add),
                title: Text('Nueva factura', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  if (transaccionesDisponibles <= 0) {
                    _mostrarDialogoBloqueado(context);
                    return;
                  }
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => FacturaScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.list),
                title: Text('Ver emitidas', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ListadoFacturasScreen()),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.receipt_long),
            title: Text('Notas de Crédito', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: Icon(Icons.add),
                title: Text('Nueva Nota de crédito', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  if (transaccionesDisponibles <= 0) {
                    _mostrarDialogoBloqueado(context);
                    return;
                  }
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => NotaCreditoScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.list),
                title: Text('Ver emitidas', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ListadoNotasCreditoScreen()),
                  );
                },
              ),
            ],
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.sync),
            title: Text('Sincronización', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => SyncScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Cerrar sesión', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
