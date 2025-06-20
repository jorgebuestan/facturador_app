import 'package:facturador_app/features/clientes/screen/cliente_screen.dart';
import 'package:facturador_app/features/establecimientos/screens/establecimiento_screen.dart';
import 'package:facturador_app/features/productos/screen/producto_screen.dart';
import 'package:facturador_app/features/puntoventa/screens/puntoventa_screen.dart';
import 'package:flutter/material.dart';

class RegistrosScreen extends StatefulWidget {
  final int initialTabIndex;

  const RegistrosScreen({super.key, this.initialTabIndex = 0});

  @override
  State<RegistrosScreen> createState() => _RegistrosScreenState();
}

class _RegistrosScreenState extends State<RegistrosScreen> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialTabIndex;
  }

  Widget buildCategoryButton(String label, int index, Color activeColor) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Color(0xFFCDE3FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? activeColor : Color(0xFFCDE3FF),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? Colors.white : Color(0xFF090452),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildContent() {
    switch (selectedIndex) {
      case 0:
        return ClienteListScreen();
      case 1:
        return ProductosScreen();
      case 2:
        return EstablecimientoScreen();
      case 3:
        return PuntoventaScreen();
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registros'),
        centerTitle: true,
        backgroundColor: const Color(0xFF090452),
        foregroundColor: Colors.white,
        actions: const [Icon(Icons.help_outline)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Botones tipo categorías
            Row(
              children: [
                buildCategoryButton("Clientes", 0, Color(0xFFFF9600)),
                buildCategoryButton("Productos", 1, Color(0xFFFF9600)),
              ],
            ),
            Row(
              children: [
                buildCategoryButton("Establecimientos", 2, Color(0xFFFF9600)),
                buildCategoryButton("Puntos de venta", 3, Color(0xFFFF9600)),
              ],
            ),
            const SizedBox(height: 12),
            // Contenido variable
            Expanded(child: buildContent()),
          ],
        ),
      ),
    );
  }
}
