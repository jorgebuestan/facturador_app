import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/nuevo_registro_screen.dart';
import '../screens/factura_screen.dart';
import '../screens/listado_facturas.dart';
import '../screens/dashboard_screen.dart';
import '../screens/perfil_screen.dart';
import '../screens/notacredito_screen.dart';
import '../screens/listado_notascredito.dart';
import 'package:facturador_app/helpers/auth_storage.dart';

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
    try {
      final profile = await AuthStorage.readProfile();

      // Si el widget ya no está en árbol, salimos silenciosamente
      if (!mounted) return;

      setState(() {
        transaccionesDisponibles =
            int.tryParse(profile?['transacciones_disponibles']?.toString() ?? '0') ?? 0;
      });
    } catch (e) {
      if (!mounted) return;
      // opcional: podrías loguear o dejar en 0
      setState(() => transaccionesDisponibles = 0);
    }
  }
  
  void _mostrarDialogoBloqueado(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text("Sin Transacciones"),
          ],
        ),
        content: const Text(
          "No tienes transacciones disponibles para emitir facturas o notas de crédito.",
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Entendido"),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      // Limpia solo el estado de autenticación guardado
      await AuthStorage.clearAll(); // ⇦ ver nota abajo si no existe este método
    } catch (_) {
      // opcional: puedes loguear el error
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dContext) => AlertDialog(
        title: const Text("Cerrar sesión"),
        content: const Text("¿Estás seguro que deseas cerrar sesión?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dContext).pop(),
            child: const Text("Cancelar"),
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
            child: const Text("Cerrar sesión"),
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
              decoration: const BoxDecoration(color: Color(0xFF090452)),
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('assets/images/facplus_icon.png', height: 32),
                  const SizedBox(width: 8),
                  const Text(
                    'FacPlus',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Menú principal', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) =>  PerfilScreen()),
              );
            },
          ),
          ExpansionTile(
            leading: const Icon(Icons.folder),
            title: const Text('Registros', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: const Icon(Icons.group),
                title: const Text('Clientes', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const NuevoRegistroScreen(initialTab: 0)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart),
                title: const Text('Productos', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const NuevoRegistroScreen(initialTab: 1)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.store),
                title: const Text('Establecimientos', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const NuevoRegistroScreen(initialTab: 2)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.point_of_sale),
                title: const Text('Puntos de Venta', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const NuevoRegistroScreen(initialTab: 3)),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Facturas', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Nueva factura', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  if (transaccionesDisponibles <= 0) {
                    _mostrarDialogoBloqueado(context);
                    return;
                  }
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FacturaScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.list),
                title: const Text('Ver emitidas', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ListadoFacturasScreen()),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Notas de Crédito', style: TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Nueva Nota de crédito', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  if (transaccionesDisponibles <= 0) {
                    _mostrarDialogoBloqueado(context);
                    return;
                  }
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => NotaCreditoScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.list),
                title: const Text('Ver emitidas', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ListadoNotasCreditoScreen()),
                  );
                },
              ),
            ],
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
