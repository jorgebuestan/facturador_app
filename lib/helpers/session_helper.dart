// lib/helpers/session_helper.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'auth_storage.dart';
import '../config.dart';

class SessionHelper {
  /// Devuelve el RUC garantizado: primero intenta leerlo del perfil; si no,
  /// lo consulta al backend y lo persiste en AuthStorage.
  static Future<String?> getRucEnsured() async {
    // 1) intenta leer del perfil
    final profile = await AuthStorage.readProfile();
    final fromProfile = profile?['ruc']?.toString() ?? '';
    if (fromProfile.isNotEmpty) return fromProfile;

    // 2) si no hay, consulta al API y persiste
    final token = await AuthStorage.readToken();
    if (token == null || token.isEmpty) return null;

    final uri = Uri.parse('${AppConfig.baseUrl}/api/movil/usuario');
    final resp = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (resp.statusCode != 200) return null;

    final data = jsonDecode(resp.body);
    final rucApi = (data['ruc'] ?? data['user']?['ruc'] ?? '').toString();

    if (rucApi.isEmpty) return null;

    // merge con el perfil existente y persistir
    final merged = {...(profile ?? {}), 'ruc': rucApi};
    await AuthStorage.saveProfile(merged);
    return rucApi;
  }
}
