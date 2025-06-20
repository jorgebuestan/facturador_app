import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:facturador_app/core/utils/parseApiResponse.dart';

class ClienteRepository {
  final ApiClient apiClient;
  ClienteRepository({required this.apiClient});

  Future<List<ClienteModel>> obtenerTodosClientes({
    required String ruc, //0 false no ver ; 1 true ver eliminados
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerClientes',
        data: {'ruc': ruc},
      );
      final clienteResponse = parseApiResponse<ClienteModel>(
        response,
        (json) => ClienteModel.fromJson(json),
      );

      return clienteResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Obtener Clientes: ${e.toString()}',
      );
    }
  }

  // Registrar un nuevo cliente
  Future<ClienteModel> registrarCliente({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/RegistrarCliente',
        data: data,
      );

      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ?? 'Error al registrar el cliente',
        );
      }

      return ClienteModel.fromJson(response);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado al registrar el cliente: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarEstadoCliente({
    required String ruc,
    required String documento,
    required int estado,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarEstadoCliente',
        data: {'ruc': ruc, 'documento': documento, 'estado': estado},
      );

      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el estado del cliente',
        );
      }

      return true;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado al actualizar el estado del cliente: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarInformacionCliente({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarInformacionCliente',
        data: data,
      );

      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar la información del cliente',
        );
      }

      return true;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado al actualizar la información del cliente: ${e.toString()}',
      );
    }
  }
}
