
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'loading_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:facturador_app/config.dart';
import '../helpers/DatabaseHelper.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Debes ingresar RUC y contraseña")),
      );
      return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => LoadingScreen()));

    final response = await http.post( 
      Uri.parse('${AppConfig.baseUrl}/api/movil/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    Navigator.pop(context);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['CodigoError'] == 200) {
        final token = data['token'];

        final userResp = await http.get( 
          Uri.parse('${AppConfig.baseUrl}/api/movil/usuario'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );

        if (userResp.statusCode == 200) {
          final userData = jsonDecode(userResp.body);
          final ruc = userData['user']['ruc'];
          final diasExp = data['dias_expiracion'];
          final fechaExp = data['fecha_expiracion_firma'];

          final db = await DatabaseHelper.database;
          await db.delete('auth');
          await db.insert('auth', {
            'email': email,
            'password': password,
            'token': token,
            'token_timestamp': DateTime.now().toIso8601String(),
            'ruc': ruc,
            'dias_expiracion': diasExp,
            'fecha_expiracion': fechaExp
          });

          // Delay para asegurar que el insert en SQLite se complete
          await Future.delayed(Duration(milliseconds: 150));

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => DashboardScreen()),
            (Route<dynamic> route) => false,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['DescripcionError'] ?? "Error en login")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Credenciales inválidas o error de autenticación")),
      );
    }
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
                    onPressed: () => Navigator.pop(context),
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
                        labelText: 'Ingresa tu correo electrónico',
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
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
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
                    SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: loginApi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFF9600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text('INGRESAR', style: TextStyle(color: Colors.white)),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
