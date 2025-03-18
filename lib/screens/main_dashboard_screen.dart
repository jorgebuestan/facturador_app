  import 'package:flutter/material.dart';
  import '../widgets/info_box.dart';
  import '../widgets/matrix_box.dart';
  import 'user_profile_screen.dart'; // Importa la nueva pantalla

  class MainDashboardScreen extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Encabezado (color #10075B)
              GestureDetector(
                onTap: () {
                  // Navegar a la pantalla de perfil de usuario
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => UserProfileScreen()),
                  );
                },
                child: Container(
                  height: 100, // Altura del encabezado
                  color: Color(0xFF10075B),
                  padding: EdgeInsets.only(left: 20),
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 65, // Tamaño del logo
                    height: 65,
                  ),
                ),
              ),
              SizedBox(height:25),
              // Rectángulo vertical y texto "FACTURACIÓN"
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    // Rectángulo vertical angosto
                    Container(
                      width: 5,
                      height: 30,
                      color: Color(0xFF10075B),
                    ),
                    SizedBox(width: 10),
                    // Texto "FACTURACIÓN"
                    Text(
                      'FACTURACIÓN',
                      style: TextStyle(
                        color: Color(0xFF10075B),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height:10),
              // Caja principal (color #CDE3FF)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: InfoBox(
                  height: 200,
                  color: Color(0xFFCDE3FF),
                  child: Center(
                    child: Text(
                      'Contenido de la caja principal',
                      style: TextStyle(
                        color: Color(0xFF10075B),
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              // Dos cajas pequeñas (una al lado de la otra)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    // Caja izquierda (borde #10075B)
                    Expanded(
                      child: InfoBox(
                        height: 100,
                        color: Colors.white,
                        borderColor: Color(0xFF10075B),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center, // Centrar verticalmente
                            crossAxisAlignment: CrossAxisAlignment.center, // Centrar horizontalmente
                            children: [
                              Text(
                                'Fecha de caducidad',
                                style: TextStyle(
                                  color: Color(0xFF10075B),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center, // Centrar el texto
                              ),
                              SizedBox(height: 10),
                              Text(
                                '05/03/2026',
                                style: TextStyle(
                                  color: Color(0xFF10075B),
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center, // Centrar el texto
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    // Caja derecha (color #00BCE2)
                    Expanded(
                      child: InfoBox(
                        height: 100,
                        color: Color(0xFF00BCE2),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center, // Centrar verticalmente
                            crossAxisAlignment: CrossAxisAlignment.center, // Centrar horizontalmente
                            children: [
                              Text(
                                'RECARGAR MÁS FACTURAS',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center, // Centrar el texto
                              ),
                              SizedBox(height: 10),
                              Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 45),
              // Línea divisoria
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Divider(
                  color: Color(0xFF7B7B7B),
                  thickness: 1,
                ),
              ),
              SizedBox(height: 40),
              // Matriz de cajas (3 filas y 2 columnas)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 35),
                child: Column(
                  children: [
                    // Fila 1
                    Row(
                      children: [
                        // Caja 1
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 1
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/nueva_factura.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Nueva Factura', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        // Caja 2
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 2
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/registros.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Registros', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Fila 2
                    Row(
                      children: [
                        // Caja 3
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 3
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/logo.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Nota de Crédito', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        // Caja 4
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 4
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/logo.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Nota de Débito', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Fila 3
                    Row(
                      children: [
                        // Caja 5
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 5
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/logo.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'No Autorizadas', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        // Caja 6
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Acción al presionar la caja 6
                            },
                            child: MatrixBox(
                              size: 150,
                              color: Color(0xFFCDE3FF),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/reportes.png',
                                    width: 80, // 65% del tamaño de la caja
                                    height: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Reportes', // Personaliza el texto
                                    style: TextStyle(
                                      color: Color(0xFF10075B),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      );
    }
  }