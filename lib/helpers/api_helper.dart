
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:facturador_app/helpers/DatabaseHelper.dart';
import 'package:facturador_app/screens/welcome_screen.dart';

class ApiResult {
  final bool success;
  final dynamic data;
  final int? statusCode;
  final String? errorTitle;
  final String? errorMessage;

  ApiResult({
    required this.success,
    this.data,
    this.statusCode,
    this.errorTitle,
    this.errorMessage,
  });
}

class ApiHelper {
  /// Obtiene el token almacenado sin validar caducidad local
  static Future<String?> _getToken() async {
    final db = await DatabaseHelper.database;
    final result = await db.query('auth', limit: 1);
    if (result.isEmpty) return null;
    return result.first['token'] as String;
  }

  /// Manejo centralizado de peticiones POST
  static Future<ApiResult> post(
    BuildContext context,
    String url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    bool requireAuth = true,
  }) async {
    String? token;
    if (requireAuth) {
      token = await _getToken();
      if (token == null) {
        return ApiResult(
          success: false,
          errorTitle: "Sin token",
          errorMessage: "No se encontró un token válido. Por favor, inicia sesión nuevamente.",
        );
      }
    }

    final mergedHeaders = {
      'Content-Type': 'application/json',
      if (requireAuth) 'Authorization': 'Bearer $token',
      if (headers != null) ...headers,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: mergedHeaders,
        body: body,
        encoding: encoding,
      );

      // Manejo de error 401: redirigir al login y limpiar datos
      if (response.statusCode == 401) {
        final db = await DatabaseHelper.database;
        await db.delete('auth');
        await db.delete('user');
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => WelcomeScreen()),
            (route) => false,
          );
        }
        return ApiResult(
          success: false,
          statusCode: response.statusCode,
          errorTitle: "Sesión no válida",
          errorMessage: "Debes iniciar sesión nuevamente.",
        );
      }

      if (response.statusCode == 200) {
        return ApiResult(
          success: true,
          data: jsonDecode(response.body),
          statusCode: response.statusCode,
        );
      } else {
        // Intentar decodificar el mensaje de error de la API
        try {
          final error = jsonDecode(response.body);
          String? errorMsg;
          if (error["message"] is Map) {
            errorMsg = (error["message"] as Map).entries
                .map((e) => "${e.key}: ${(e.value is List && e.value.isNotEmpty) ? e.value[0] : e.value}")
                .join('\n');
          } else if (error["message"] is List) {
            errorMsg = (error["message"] as List).join('\n');
          } else {
            errorMsg = error["message"]?.toString() ?? error["DescripcionError"]?.toString();
          }
          return ApiResult(
            success: false,
            statusCode: response.statusCode,
            errorTitle: error["DescripcionError"] ?? "Error",
            errorMessage: errorMsg ?? "Ocurrió un error inesperado.",
            data: error,
          );
        } catch (_) {
          return ApiResult(
            success: false,
            statusCode: response.statusCode,
            errorTitle: "Error",
            errorMessage: response.reasonPhrase ?? "Ocurrió un error inesperado.",
          );
        }
      }
    } catch (e) {
      return ApiResult(
        success: false,
        errorTitle: "Error de red",
        errorMessage: "No se pudo conectar al servidor: $e",
      );
    }
  }
}
