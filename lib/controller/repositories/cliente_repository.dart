import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';

class ClienteRepository {
  final ApiClient apiClient;
  ClienteRepository({required this.apiClient});

  Future<List<Cliente>> obtenerTodosClientes({required String ruc}) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerClientes',
        data: {'ruc': ruc},
      );
      final clienteResponse = Cliente.fromJson(response);
      return [clienteResponse];
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante el login: ${e.toString()}',
      );
    }
  }

  // Registrar un nuevo cliente
  Future<Cliente> registrarCliente({
    required String ruc,
    required String documento,
    String? nombres,
    String? apellidos,
    String? razonSocial,
    String? direccion,
    String? telefono,
    String? email,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/RegistrarCliente',
        data: {
          'ruc': ruc,
          'documento': documento,
          'nombres': nombres,
          'apellidos': apellidos,
          'razonSocial': razonSocial,
          'direccion': direccion,
          'telefono': telefono,
          'email': email,
        },
      );
      return Cliente.fromJson(response);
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
}
