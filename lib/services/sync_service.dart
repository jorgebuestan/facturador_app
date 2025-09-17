import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

import 'package:facturador_app/config.dart';
import '../helpers/auth_storage.dart';

/// Modelo simple para manejar las transacciones
class TransaccionesInfo {
  final int? disponibles;
  final int? totales;
  final int? consumidas;

  const TransaccionesInfo({this.disponibles, this.totales, this.consumidas});

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  /// Intenta construir desde cualquiera de las claves comunes
  factory TransaccionesInfo.fromDynamic(dynamic root) {
    if (root is! Map) return const TransaccionesInfo();

    // Algunos backends devuelven { data: {...} } o { message: {...} }
    final candidates = <dynamic>[
      root,
      root['data'],
      root['message'],
    ].where((e) => e is Map).cast<Map>();

    int? disp, tot, cons;
    for (final m in candidates) {
      disp ??= _asInt(m['transacciones_disponibles'] ?? m['disponibles']);
      tot  ??= _asInt(m['transacciones_totales'] ?? m['totales']);
      cons ??= _asInt(m['transacciones_consumidas'] ?? m['consumidas']);
    }
    return TransaccionesInfo(disponibles: disp, totales: tot, consumidas: cons);
  }

  bool get isEmpty =>
      disponibles == null && totales == null && consumidas == null;

  Map<String, dynamic> toProfilePatch() => {
        if (disponibles != null) 'transacciones_disponibles': disponibles,
        if (totales != null) 'transacciones_totales': totales,
        if (consumidas != null) 'transacciones_consumidas': consumidas,
      };
}

class SyncService {
  /// Llama al endpoint y actualiza el perfil en AuthStorage.
  /// Devuelve la info recibida (o null si falla).
  static Future<TransaccionesInfo?> actualizarTransacciones() async {
    try {
      // 1) Sesión
      final token = await AuthStorage.readToken();
      final profile = await AuthStorage.readProfile();

      if (token == null || token.isEmpty || profile == null) return null;

      final ruc = (profile['ruc'] ?? '').toString();
      if (ruc.isEmpty) return null;

      // 2) POST a la API
      final uri = Uri.parse('${AppConfig.baseUrl}/api/movil/ObtenerTransacciones');

      final resp = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'ruc': ruc}),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode != 200) return null;

      final decoded = jsonDecode(resp.body);
      final info = TransaccionesInfo.fromDynamic(decoded);

      if (info.isEmpty) return info; // nada que guardar, pero no es error

      // 3) Persistir en el perfil solo las claves presentes
      final updatedProfile = {
        ...profile,
        ...info.toProfilePatch(),
        // marca de tiempo útil si quieres saber cuándo se actualizó
        'transacciones_updated_at': DateTime.now().toIso8601String(),
      };
      await AuthStorage.saveProfile(updatedProfile);

      return info;
    } on TimeoutException {
      // Timeout de red
      return null;
    } catch (_) {
      // Cualquier otra excepción (red, parseo, etc)
      return null;
    }
  }

  /// Helper para leer desde el perfil sin tocar la red.
  static Future<TransaccionesInfo> leerTransaccionesDePerfil() async {
    final profile = await AuthStorage.readProfile() ?? {};
    return TransaccionesInfo(
      disponibles: TransaccionesInfo._asInt(profile['transacciones_disponibles']),
      totales: TransaccionesInfo._asInt(profile['transacciones_totales']),
      consumidas: TransaccionesInfo._asInt(profile['transacciones_consumidas']),
    );
    // Si quieres, puedes exponer también el `transacciones_updated_at`
    // desde el perfil para mostrar "última actualización".
  }
}
