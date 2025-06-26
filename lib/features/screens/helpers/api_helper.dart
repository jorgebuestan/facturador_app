import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:facturador_app/features/screens/helpers/DatabaseHelper.dart';
import 'package:facturador_app/features/auth/screen/welcome_screen.dart';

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
  static Future<String?> _getValidTokenOrLogout(BuildContext context) async {
    final db = await DatabaseHelper.database;
    final result = await db.query('auth', limit: 1);
    if (result.isEmpty) return null;
    final token = result.first['token'] as String;
    final tokenTimestampStr = result.first['token_timestamp'] as String;
    final tokenTimestamp = DateTime.tryParse(tokenTimestampStr);
    if (tokenTimestamp == null) {
      await db.delete('auth');
      await db.delete('user');
      await _showExpiredDialog(context);
      return null;
    }
    final now = DateTime.now();
    final expiry = tokenTimestamp.add(Duration(hours: 24));
    if (now.isAfter(expiry)) {
      await db.delete('auth');
      await db.delete('user');
      await _showExpiredDialog(context);
      return null;
    }
    return token;
  }

  static Future<void> _showExpiredDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dContext) => AlertDialog(
            title: Text("Sesión expirada"),
            content: Text(
              "Tu sesión ha expirado. Por favor, vuelve a iniciar sesión para continuar utilizando la aplicación.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dContext).pop();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => WelcomeScreen()),
                    (route) => false,
                  );
                },
                child: Text("Aceptar"),
              ),
            ],
          ),
    );
  }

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
      token = await _getValidTokenOrLogout(context);
      if (token == null) {
        return ApiResult(
          success: false,
          errorTitle: "Sesión expirada",
          errorMessage:
              "Tu sesión ha expirado. Por favor, inicia sesión nuevamente.",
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
            // Convierte el mapa de errores en un string legible
            errorMsg = (error["message"] as Map).entries
                .map(
                  (e) =>
                      "${e.key}: ${(e.value is List && e.value.isNotEmpty) ? e.value[0] : e.value}",
                )
                .join('\n');
          } else if (error["message"] is List) {
            errorMsg = (error["message"] as List).join('\n');
          } else {
            errorMsg =
                error["message"]?.toString() ??
                error["DescripcionError"]?.toString();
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
            errorMessage:
                response.reasonPhrase ?? "Ocurrió un error inesperado.",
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
