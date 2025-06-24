import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/perfil_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:logger/logger.dart';

class PerfilRepository {
  final ApiClient apiClient;
  PerfilRepository({required this.apiClient});

  Future<PerfilResponse> obtenerPerfil({required String ruc}) async {
    try {
      final response = await apiClient.post(
        endpoint: '/GestionarPerfil',
        data: {'ruc': ruc},
      );
      final perfilResponse = PerfilResponse.fromMap(response['data']);
      return perfilResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Obtener Perfil: ${e.toString()}',
      );
    }
  }

  Future<bool> modificarFirma({
    required Map<String, dynamic> perfilData,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ModificarFirma',
        data: perfilData,
      );
      if (response['CodigoError'] == 200) {
        return true;
      } else {
        throw ServerFailure(message: 'Error al actualizar el perfil');
      }
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Actualizar Perfil: ${e.toString()}',
      );
    }
  }

  Future<bool> gestionarPerfil({
    required Map<String, dynamic> perfilData,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/GestionarPerfil',
        data: perfilData,
      );
      if (response['CodigoError'] == 200) {
        return true;
      } else {
        throw ServerFailure(message: 'Error al actualizar el perfil');
      }
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Actualizar Perfil: ${e.toString()}',
      );
    }
  }
}
