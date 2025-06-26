import 'dart:convert';
import 'dart:io';
import 'package:facturador_app/app/constant/config.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:logger/web.dart';

class ApiClient {
  final http.Client _client;
  final FlutterSecureStorage _secureStorage;

  ApiClient({http.Client? client, FlutterSecureStorage? secureStorage})
    : _client = client ?? http.Client(),
      _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<Map<String, dynamic>> get({
    required String endpoint,
    bool isAuthRequired = true,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _getHeaders(isAuthRequired: isAuthRequired);

      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(
        message: 'No hay conexión a internet. Verifique su conexión.',
      );
    } on HttpException {
      throw const NetworkException(
        message: 'Error de conexión con el servidor.',
      );
    } catch (e) {
      if (e is NetworkException || e is ServerException) rethrow;
      throw NetworkException(message: 'Error inesperado: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> post({
    required String endpoint,
    Map<String, dynamic>? data,
    bool isAuthRequired = true,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _getHeaders(isAuthRequired: isAuthRequired);
      Logger().i(
        'POST request to $uri \n with data: ${json.encode(data)} \n and headers: $headers',
      );
      final response = await _client.post(
        uri,
        headers: headers,
        body: data != null ? json.encode(data) : null,
      );

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(
        message: 'No hay conexión a internet. Verifique su conexión.',
      );
    } on HttpException {
      throw const NetworkException(
        message: 'Error de conexión con el servidor.',
      );
    } catch (e) {
      if (e is NetworkException || e is ServerException) rethrow;
      throw NetworkException(message: 'Error inesperado: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> put({
    required String endpoint,
    Map<String, dynamic>? data,
    bool isAuthRequired = true,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _getHeaders(isAuthRequired: isAuthRequired);

      final response = await _client
          .put(
            uri,
            headers: headers,
            body: data != null ? json.encode(data) : null,
          )
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(
        message: 'No hay conexión a internet. Verifique su conexión.',
      );
    } on HttpException {
      throw const NetworkException(
        message: 'Error de conexión con el servidor.',
      );
    } catch (e) {
      if (e is NetworkException || e is ServerException) rethrow;
      throw NetworkException(message: 'Error inesperado: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> delete({
    required String endpoint,
    bool isAuthRequired = true,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _getHeaders(isAuthRequired: isAuthRequired);

      final response = await _client
          .delete(uri, headers: headers)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(
        message: 'No hay conexión a internet. Verifique su conexión.',
      );
    } on HttpException {
      throw const NetworkException(
        message: 'Error de conexión con el servidor.',
      );
    } catch (e) {
      if (e is NetworkException || e is ServerException) rethrow;
      throw NetworkException(message: 'Error inesperado: ${e.toString()}');
    }
  }

  Future<Map<String, String>> _getHeaders({bool isAuthRequired = true}) async {
    final headers = <String, String>{
      ApiConstants.contentTypeHeader: ApiConstants.applicationJson,
      ApiConstants.acceptHeader: ApiConstants.applicationJson,
    };

    if (isAuthRequired) {
      final token = await _secureStorage.read(key: ApiConstants.authTokenKey);
      if (token != null && token.isNotEmpty) {
        headers[ApiConstants.authorizationHeader] = 'Bearer $token';
      }
    }

    return headers;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      return json.decode(response.body) as Map<String, dynamic>;
    }
    String errorMessage = 'Error del servidor';

    try {
      final errorData = json.decode(response.body) as Map<String, dynamic>;
      errorMessage =
          errorData['message'] ??
          errorData['DescripcionError'] ??
          'Error del servidor';
    } catch (e) {
      // If we can't parse the error response, use default message
      switch (response.statusCode) {
        case 400:
          errorMessage = 'Solicitud inválida';
          break;
        case 401:
          errorMessage = 'No autorizado. Verifique sus credenciales.';
          break;
        case 403:
          errorMessage = 'Acceso denegado';
          break;
        case 404:
          errorMessage = 'Recurso no encontrado';
          break;
        case 500:
          errorMessage = 'Error interno del servidor';
          break;
        default:
          errorMessage = 'Error del servidor (${response.statusCode})';
      }
    }

    // if (response.statusCode == 401) {
    //   throw AuthenticationException(message: errorMessage);
    // }

    throw ServerException(
      message: errorMessage,
      statusCode: response.statusCode,
    );
  }

  void dispose() {
    _client.close();
  }
}
