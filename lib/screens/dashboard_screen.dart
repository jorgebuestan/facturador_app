import 'package:flutter/material.dart';
import 'drawer_menu.dart'; // Archivo separado para el drawer

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      backgroundColor: Colors.white,
      body: Builder(
        builder: (context) => Column(
          children: [
            Container(
              color: Color(0xFF090452),
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, bottom: 12, left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Image.asset('assets/images/facplus_icon.png', height: 36),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: 'Facturación',
                        icon: Icon(Icons.keyboard_arrow_down, color: Color(0xFF090452)),
                        style: TextStyle(color: Color(0xFF090452), fontWeight: FontWeight.bold),
                        dropdownColor: Colors.white,
                        items: ['Facturación'].map((e) {
                          return DropdownMenuItem<String>(
                            value: e,
                            child: Text(e),
                          );
                        }).toList(),
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'FACTURACIÓN',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF090452),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 16),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFE8F1FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: 0.996,
                                  backgroundColor: Colors.orange[100],
                                  valueColor: AlwaysStoppedAnimation(Color(0xFF090452)),
                                  strokeWidth: 8,
                                ),
                              ),
                              Column(
                                children: [
                                  Text('996', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text('Disponibles'),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('4 Emitidas', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text('996 Disponibles'),
                            ],
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Color(0xFF090452)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  Text('Fecha de Expiración del Plan'),
                                  SizedBox(height: 4),
                                  Text('05/03/2026', style: TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.add),
                            label: Text('COMPRAR\nPLANES', textAlign: TextAlign.center),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFFF9600),
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              minimumSize: Size(120, 70),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xFF090452)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text('Fecha de Caducidad de la Firma Electrónica'),
                            SizedBox(height: 4),
                            Text('05/03/2026', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.3,
                        children: [
                          dashboardButton('Nueva Factura', Icons.add),
                          dashboardButton('Registros', Icons.folder),
                          dashboardButton('Nota de Crédito', Icons.receipt_long),
                          dashboardButton('Nota de Débito', Icons.receipt),
                          dashboardButton('No Autorizados', Icons.block),
                          dashboardButton('Reportes', Icons.bar_chart),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget dashboardButton(String title, IconData icon) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFE8F1FA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(12),
        elevation: 0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Color(0xFF090452), size: 36),
          SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFF090452), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}