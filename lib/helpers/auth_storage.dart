import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  // Keys
  static const _keyToken   = 'auth_token';
  static const _keyProfile = 'auth_profile';

  // Opciones por plataforma
  static const AndroidOptions _aOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const IOSOptions _iOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  // Instancia
  static final FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: _aOptions,
    iOptions: _iOptions,
  );

  // ---------- TOKEN ----------
  static Future<void> saveToken(String token) async {
    await _secure.write(key: _keyToken, value: token);
  }

  static Future<String?> readToken() async {
    return _secure.read(key: _keyToken);
  }

  static Future<void> clearToken() async {
    await _secure.delete(key: _keyToken);
  }

  // ---------- PERFIL ----------
  static Future<void> saveProfile(Map<String, dynamic> profile) async {
    // Guarda el perfil completo (sobrescribe)
    final json = jsonEncode(profile);
    await _secure.write(key: _keyProfile, value: json);
  }

  static Future<Map<String, dynamic>?> readProfile() async {
    final raw = await _secure.read(key: _keyProfile);
    if (raw == null) return null;
    try {
      // Este parse es más seguro que "as Map<String, dynamic>"
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearProfile() async {
    await _secure.delete(key: _keyProfile);
  }

  /// ✅ Conviene tener un "merge" para actualizar solo algunos campos del perfil
  static Future<void> updateProfile(Map<String, dynamic> patch) async {
    final current = await readProfile() ?? <String, dynamic>{};
    final merged = {...current, ...patch};
    await saveProfile(merged);
  }

  /// 🔎 Atajo útil para leer el RUC desde el perfil
  static Future<String?> readRuc() async {
    final p = await readProfile();
    return p?['ruc']?.toString();
  }

  /// 🧹 Úsalo en el logout
  static Future<void> clearAll() async {
    await _secure.deleteAll();
  }
}
