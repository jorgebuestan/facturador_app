import 'package:facturador_app/app/constant/config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();
  final _authKey = ApiConstants.authTokenKey;
  final _userDataKey = ApiConstants.userDataKey;

  Future<void> saveToken(String token) async {
    await _storage.write(key: _authKey, value: token);
  }

  Future<void> saveUserData(String userData) async {
    await _storage.write(key: _userDataKey, value: userData);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _authKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _authKey);
  }

  Future<bool> hasToken() async {
    String? token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
