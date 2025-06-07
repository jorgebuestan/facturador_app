import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'loading_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:facturador_app/app/constant/config.dart';
import '../helpers/DatabaseHelper.dart';
import '../auth/screen/welcome_screen.dart';
import '../helpers/sync_helper.dart';
import '../helpers/device_init_helper.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController rucController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> loginApi() async {
    final email = rucController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Debes ingresar email y contraseña")),
        );
      }
      return;
    }

    // NUEVO: Detecta si es la PRIMERA VEZ usando DeviceInitHelper
    final alreadyInitialized = await DeviceInitHelper.isDeviceInitialized();
    final bool firstTime = !alreadyInitialized;

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => LoadingScreen(
              mode: firstTime ? LoadingMode.full : LoadingMode.partial,
              onLoad: (updateProgress) async {
                // --- LOGIN ---
                updateProgress(0.01);
                final response = await http.post(
                  Uri.parse('${ApiConstants.baseUrl}/api/movil/login'),
                  headers: {
                    'Content-Type': 'application/json',
                    'Accept': 'application/json',
                  },
                  body: jsonEncode({'email': email, 'password': password}),
                );
                updateProgress(0.05);

                if (response.statusCode != 200) {
                  throw "Credenciales inválidas o error de autenticación";
                }
                final data = jsonDecode(response.body);

                if (data['CodigoError'] != 200) {
                  throw data['DescripcionError'] ?? "Error en login";
                }
                final token = data['token'];
                final userResp = await http.post(
                  Uri.parse('${ApiConstants.baseUrl}/api/movil/usuario'),
                  headers: {
                    'Authorization': 'Bearer $token',
                    'Accept': 'application/json',
                  },
                );
                updateProgress(0.1);

                if (userResp.statusCode != 200) {
                  throw "Error al obtener datos del usuario";
                }
                final userData = jsonDecode(userResp.body);

                // Guardar datos de usuario en la base local
                final db = await DatabaseHelper.database;
                await db.transaction((txn) async {
                  await txn.delete('auth');
                  await txn.insert('auth', {
                    'email': email,
                    'password': password,
                    'ruc': userData['user']['ruc'],
                    'tipo_plan': data['tipo_plan'],
                    'fecha_expiracion_plan': data['fecha_expiracion_plan'],
                    'fecha_emision_firma': data['fecha_emision_firma'],
                    'fecha_expiracion_firma': data['fecha_expiracion_firma'],
                    'dias_expiracion': data['dias_expiracion'],
                    'autoridad_certificacion': data['autoridad_certificacion'],
                    'token': token,
                    'token_timestamp': DateTime.now().toIso8601String(),
                  });
                });

                updateProgress(0.15);

                // --- SINCRONIZACIÓN ---
                if (firstTime) {
                  await SyncHelper.synchronize(SyncType.full, (double p) {
                    updateProgress(0.15 + p * 0.85);
                  });
                  await DeviceInitHelper.setDeviceInitialized(); // MARCA COMO INICIALIZADO
                } else {
                  await SyncHelper.synchronize(SyncType.partial, (double p) {
                    updateProgress(0.15 + p * 0.85);
                  });
                }
                updateProgress(1.0);
              },
            ),
      ),
    );

    if (result == true && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  void dispose() {
    rucController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF090452),
      body: Column(
        children: [
          SafeArea(
            child: Container(
              color: Color(0xFF090452),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => WelcomeScreen()),
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),
                  Image.asset('assets/images/facplus_icon.png', height: 38),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.white,
              width: double.infinity,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SizedBox(height: 60),
                    Image.asset('assets/images/logo_plus.png', height: 80),
                    SizedBox(height: 50),
                    TextField(
                      controller: rucController,
                      decoration: InputDecoration(
                        labelText: 'Ingresa tu correo electrónico o RUC',
                        border: UnderlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Ingresa tu contraseña',
                        border: UnderlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 40),
                    CustomButton(
                      text: 'INICIAR SESIÓN',
                      backgroundColor: Color(0xFFFF9600),
                      textColor: Color.fromARGB(255, 255, 255, 255),
                      onPressed: loginApi,
                      fontSize: 14,
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
