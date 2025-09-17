import 'package:facturador_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'loading_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:facturador_app/config.dart';
import 'welcome_screen.dart';
import '../helpers/device_init_helper.dart';
import '../helpers/auth_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController rucController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> loginApi() async {
  final emailOrRuc = rucController.text.trim();
  final password = passwordController.text.trim();

  if (emailOrRuc.isEmpty || password.isEmpty) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Debes ingresar email/RUC y contraseña")),
    );
    return;
  }

  // Solo online (corregido: == en vez de contains)
  final connectivity = await Connectivity().checkConnectivity();
  if (connectivity == ConnectivityResult.none) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Sin conexión a Internet")),
    );
    return;
  }

  final alreadyInitialized = await DeviceInitHelper.isDeviceInitialized();
  final bool firstTime = !alreadyInitialized;

  final result = await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => LoadingScreen(
        mode: firstTime ? LoadingMode.full : LoadingMode.partial,
        onLoad: (updateProgress) async {
          try {
            // =================
            // 1) LOGIN
            // =================
            updateProgress(0.10);
            final loginResp = await http.post(
              Uri.parse('${AppConfig.baseUrl}/api/movil/login'),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode({'email': emailOrRuc, 'password': password}),
            );

            debugPrint('LOGIN → status: ${loginResp.statusCode}');
            debugPrint('LOGIN → body: ${loginResp.body}');

            if (loginResp.statusCode != 200) {
              throw "Credenciales inválidas o error de autenticación";
            }
            final loginData = jsonDecode(loginResp.body);
            if (loginData['CodigoError'] != 200) {
              throw (loginData['DescripcionError'] ?? "Error en login");
            }

            final token = (loginData['token'] ?? '').toString();
            if (token.isEmpty) throw 'El login no retornó token';

            await AuthStorage.saveToken(token);

            // =================
            // 2) USUARIO (para obtener RUC)
            // =================
            updateProgress(0.40);
            final usuarioResp = await http.post(
              Uri.parse('${AppConfig.baseUrl}/api/movil/usuario'),
              headers: {
                'Authorization': 'Bearer $token',
                'Accept': 'application/json',
              },
            );

            debugPrint('usuarioResp → status: ${usuarioResp.statusCode}');
            debugPrint('usuarioResp → body: ${usuarioResp.body}');

            if (usuarioResp.statusCode != 200) {
              throw "Error al consultar /usuario";
            }
            final usuarioData = jsonDecode(usuarioResp.body);
            // Estructura esperada: { "user": { "id":..., "name":..., "ruc":..., "email":... } }
            final Map<String, dynamic>? user = (usuarioData['user'] as Map?)?.cast<String, dynamic>();
            if (user == null) throw "Respuesta de /usuario inválida";
            final String ruc = (user['ruc'] ?? '').toString();
            if (ruc.isEmpty) throw "El endpoint /usuario no devolvió RUC";

            // =================
            // 3) OBTENER PERFIL (ya con token; el RUC lo guardamos para el resto)
            // =================
            updateProgress(0.70);
            final perfilResp = await http.post(
              Uri.parse('${AppConfig.baseUrl}/api/movil/ObtenerPerfil'),
              headers: {
                'Authorization': 'Bearer $token',
                'Accept': 'application/json',
                'Content-Type': 'application/json',           // <- importante
              },
              body: jsonEncode({'ruc': ruc}),                 // <- AQUÍ envías el RUC
            );



            debugPrint('perfilResp → status: ${perfilResp.statusCode}');
            debugPrint('perfilResp → body: ${perfilResp.body}');

            if (perfilResp.statusCode != 200) {
              throw "Error al obtener el perfil del usuario";
            }
            final perfilData = jsonDecode(perfilResp.body);
            if (perfilData['CodigoError'] != 200 || perfilData['message'] == null) {
              throw (perfilData['DescripcionError'] ??
                  "El endpoint ObtenerPerfil no devolvió datos válidos");
            }
            final msg = (perfilData['message'] as Map).cast<String, dynamic>();

            // =================
            // 4) PERFIL A GUARDAR
            // =================
            final profile = <String, dynamic>{
              // Datos del login (si tu backend los emite)
              'tipo_plan': loginData['tipo_plan'],
              'dias_expiracion': loginData['dias_expiracion'],
              'transacciones_disponibles': loginData['transacciones_disponibles'],
              'transacciones_totales': loginData['transacciones_totales'],
              'transacciones_consumidas': loginData['transacciones_consumidas'],
              'fecha_expiracion_plan': loginData['fecha_expiracion_plan'],
              'fecha_expiracion_firma': loginData['fecha_expiracion_firma'],
              'fecha_emision_firma': loginData['fecha_emision_firma'],
              'autoridad_certificacion': loginData['autoridad_certificacion'],

              // RUC desde /usuario (clave para el resto de pantallas)
              'ruc': ruc,

              // Crudo del perfil
              'perfil_message_raw': msg,

              // Algunos “atajos”
              'id': msg['id'],
              'id_usuario': msg['id_usuario'],
              'apellidos': msg['apellidos'],
              'nombres': msg['nombres'],
              'razon_social': msg['razon_social'],
              'obligado_contabilidad': msg['obligado_contabilidad'],
              'id_tipo_contribuyente': msg['id_tipo_contribuyente'],
              'id_tipo_regimen': msg['id_tipo_regimen'],
              'direccion': msg['direccion'],
              'direccion_sucursal': msg['direccion_sucursal'],
              'telefono': msg['telefono'],
              'email': msg['email'],
              'firma_electronica': msg['firma_electronica'],
              'clave_firma': msg['clave_firma'],
              'contribuyente_especial': msg['contribuyente_especial'],
              'email_comprobante_electronico': msg['email_comprobante_electronico'],
              'id_tipo_ambiente': msg['id_tipo_ambiente'],
              'imprimir_ticket': msg['imprimir_ticket'],
              'autorizar_comprobantes_automaticamente': msg['autorizar_comprobantes_automaticamente'],
              'logo': msg['logo'],
              'estado': msg['estado'],
              'id_tipo_plan': msg['id_tipo_plan'],
              'id_tipo_registro': msg['id_tipo_registro'],
              'created_at': msg['created_at'],
              'updated_at': msg['updated_at'],

              // Subobjeto user (si también lo devuelve ObtenerPerfil)
              'user_id': msg['user']?['id'],
              'user_name': msg['user']?['name'],
              'user_ruc': ruc, // forzamos el ruc correcto desde /usuario
              'user_email': msg['user']?['email'],
              'user_created_at': msg['user']?['created_at'],
              'user_updated_at': msg['user']?['updated_at'],
              'user_last_login_at': msg['user']?['last_login_at'],

              // Auxiliares
              'email_o_ruc_ingresado': emailOrRuc,
              'token_timestamp': DateTime.now().toIso8601String(),
            }; 

            await AuthStorage.saveProfile(profile);
            final test = await AuthStorage.readProfile();
            debugPrint('🔐 Perfil guardado? ${test != null}  keys=${test?.keys}');

            if (firstTime) {
              await DeviceInitHelper.setDeviceInitialized();
            }

            updateProgress(1.0);
          } catch (e) {
            // Deja que LoadingScreen muestre el error bonito
            rethrow;
          }
        },
      ),
    ),
  );

  if (result == true && mounted) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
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
      backgroundColor: const Color(0xFF090452),
      body: Column(
        children: [
          SafeArea(
            child: Container(
              color: const Color(0xFF090452),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    Image.asset('assets/images/logo_plus.png', height: 80),
                    const SizedBox(height: 50),
                    TextField(
                      controller: rucController,
                      decoration: const InputDecoration(
                        labelText: 'Ingresa tu correo electrónico o RUC',
                        border: UnderlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Ingresa tu contraseña',
                        border: const UnderlineInputBorder(),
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
                    const SizedBox(height: 40),
                    CustomButton(
                      text: 'INICIAR SESIÓN',
                      backgroundColor: const Color(0xFFFF9600),
                      textColor: Colors.white,
                      onPressed: loginApi,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 40),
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
