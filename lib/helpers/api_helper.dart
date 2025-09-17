// lib/helpers/api_helper.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:facturador_app/helpers/auth_storage.dart';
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
  /// Lee el token desde AuthStorage (sin SQLite)
  static Future<String?> _getToken() async {
    try {
      final token = await AuthStorage.readToken();
      if (token == null || token.isEmpty) return null;
      return token;
    } catch (_) {
      return null;
    }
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
          errorTitle: "Sesión",
          errorMessage: "No se encontró un token válido. Inicia sesión nuevamente.",
        );
      }
    }

    final mergedHeaders = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (requireAuth) 'Authorization': 'Bearer $token',
      ...?headers,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: mergedHeaders,
        body: body,
        encoding: encoding,
      );

      // 401 → ir a pantalla de bienvenida (logout visual)
      if (response.statusCode == 401) {
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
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

      // Intenta decodificar como JSON siempre que sea posible
      dynamic parsed;
      try {
        parsed = jsonDecode(response.body);
      } catch (_) {
        parsed = response.body; // no-json
      }

      if (response.statusCode == 200) {
        return ApiResult(
          success: true,
          data: parsed,
          statusCode: response.statusCode,
        );
      } else {
        // Construir mensaje de error amigable si viene JSON
        String? errorMsg;
        String? errorTitle;

        if (parsed is Map) {
          errorTitle = (parsed['DescripcionError'] ?? parsed['error'] ?? 'Error').toString();

          if (parsed['message'] is Map) {
            errorMsg = (parsed['message'] as Map).entries
                .map((e) {
                  final v = e.value;
                  final first = (v is List && v.isNotEmpty) ? v.first : v;
                  return "${e.key}: $first";
                })
                .join('\n');
          } else if (parsed['message'] is List) {
            errorMsg = (parsed['message'] as List).join('\n');
          } else {
            errorMsg = parsed['message']?.toString() ?? parsed['DescripcionError']?.toString();
          }
        }

        return ApiResult(
          success: false,
          statusCode: response.statusCode,
          errorTitle: errorTitle ?? "Error",
          errorMessage: errorMsg ?? (response.reasonPhrase ?? "Ocurrió un error inesperado."),
          data: parsed,
        );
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
