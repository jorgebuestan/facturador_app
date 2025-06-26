import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:facturador_app/core/utils/parseApiResponse.dart';

class ProductosRepository {
  final ApiClient apiClient;
  ProductosRepository({required this.apiClient});

  Future<List<ProductosModel>> obtenerTodosProductos({
    required String ruc,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerProductos',
        data: {'ruc': ruc},
      );
      final productoResponse = parseApiResponse<ProductosModel>(
        response,
        (json) => ProductosModel.fromJson(json),
      );
      return productoResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Obtener Productos: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarEstadoProducto({
    required String ruc,
    required String codigo,
    required int estado,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarEstadoProducto',
        data: {'ruc': ruc, 'codigo_producto': codigo, 'estado': estado},
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el estado del producto',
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
            'Error inesperado durante Actualizar Estado Producto: ${e.toString()}',
      );
    }
  }

  Future<bool> registrarProducto({required Map<String, dynamic> data}) async {
    try {
      final response = await apiClient.post(
        endpoint: '/RegistrarProducto',
        data: data,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ?? 'Error al registrar el producto',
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
        message: 'Error inesperado durante Registrar Producto: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarInformacionProducto({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarProducto',
        data: data,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ?? 'Error al actualizar el producto',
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
            'Error inesperado durante Actualizar Producto: ${e.toString()}',
      );
    }
  }
}
