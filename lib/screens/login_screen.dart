import 'package:facturador_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'loading_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:facturador_app/config.dart';
import '../helpers/DatabaseHelper.dart';
import 'welcome_screen.dart';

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

    print('[LOGIN] Iniciando proceso de login...');
    print('[LOGIN] Email: ${email.isEmpty ? 'VACÍO' : 'PROVIDO'}');
    print('[LOGIN] Password: ${password.isEmpty ? 'VACÍO' : 'PROVIDO'}');

    if (email.isEmpty || password.isEmpty) {
      print('[LOGIN ERROR] Campos vacíos detectados');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Debes ingresar email y contraseña")),
      );
      return;
    }

    print('[NAVIGATION] Mostrando LoadingScreen...');
    Navigator.push(context, MaterialPageRoute(builder: (_) => LoadingScreen()));

    try {
      print('[API] Realizando petición a /api/movil/login...');
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/api/movil/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('[API] Respuesta recibida. Status: ${response.statusCode}');
      print('[API] Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[API] Datos decodificados: $data');

        if (data['CodigoError'] == 200) {
          print('[AUTH] Login exitoso, obteniendo token...');
          final token = data['token'];
          print('[AUTH] Token recibido: ${token != null ? 'VÁLIDO' : 'NULO'}');

          print('[API] Obteniendo datos del usuario...');
          final userResp = await http.post(
            Uri.parse('${AppConfig.baseUrl}/api/movil/usuario'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );

          print('[API] Respuesta de usuario. Status: ${userResp.statusCode}');
          print('[API] Body usuario: ${userResp.body}');

          if (userResp.statusCode == 200) {
            final userData = jsonDecode(userResp.body);
            print('[USER] Datos usuario: $userData');

            final ruc = userData['user']['ruc'];
            final diasExp = data['dias_expiracion'];
            final fechaExp = data['fecha_expiracion_firma'];

            print('[DB] Preparando transacción...');
            final db = await DatabaseHelper.database;
            
            try {
              await db.transaction((txn) async {
                print('[DB] Eliminando datos antiguos...');
                await txn.delete('auth');
                
                print('[DB] Insertando nuevos datos...');
                await txn.insert('auth', {
                  'email': email,
                  'password': password,
                  'token': token,
                  'token_timestamp': DateTime.now().toIso8601String(),
                  'ruc': ruc,
                  'dias_expiracion': diasExp,
                  'fecha_expiracion': fechaExp
                });
              });
              print('[DB] Transacción completada con éxito');
            } catch (dbError) {
              print('[DB ERROR] Error en transacción: $dbError');
              rethrow;
            }

            print('[NAVIGATION] Esperando 3 segundos...');
            await Future.delayed(Duration(seconds: 2));
            
            print('[NAVIGATION] Redirigiendo a DashboardScreen...');
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => DashboardScreen()),
              (Route<dynamic> route) => false,
            );
            print('[NAVIGATION] Redirección completada');
          } else {
            print('[USER ERROR] Error al obtener datos del usuario');
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error al obtener datos del usuario")),
            );
          }
        } else {
          print('[AUTH ERROR] Error en login: ${data['DescripcionError']}');
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['DescripcionError'] ?? "Error en login")),
          );
        }
      } else {
        print('[API ERROR] Error en la petición: ${response.statusCode}');
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Credenciales inválidas o error de autenticación")),
        );
      }
    } catch (e) {
      print('[GLOBAL ERROR] Excepción capturada: $e');
      print('[GLOBAL ERROR] StackTrace: ${e is Error ? e.stackTrace : ''}');
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error en la conexión: ${e.toString()}")),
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
          )
        ],
      ),
    );
  }
}
