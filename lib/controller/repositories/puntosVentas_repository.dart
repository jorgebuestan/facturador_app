import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:facturador_app/core/utils/parseApiResponse.dart';

class PuntosVentasRepository {
  final ApiClient apiClient;
  PuntosVentasRepository({required this.apiClient});

  Future<List<PuntosVentasModel>> obtenerTodosPuntosVentas({
    required String ruc,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerPuntosVenta',
        data: {'ruc': ruc},
      );

      final puntosVentasResponse = parseApiResponse<PuntosVentasModel>(
        response,
        (json) => PuntosVentasModel.fromJson(json),
      );
      // funcion para traer solo los puntos cuyo id_tip_comprobante = 1
      return puntosVentasResponse
          .where((punto) => punto.idTipoComprobante == 1)
          .toList();
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado durante Obtener Puntos de Ventas: ${e.toString()}',
      );
    }
  }

  Future<List<PuntosVentasModel>> obtenerPuntosVentas({
    required String ruc,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerPuntosVenta',
        data: {'ruc': ruc},
      );

      final puntosVentasResponse = parseApiResponse<PuntosVentasModel>(
        response,
        (json) => PuntosVentasModel.fromJson(json),
      );

      return puntosVentasResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado durante Obtener Puntos de Ventas: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarEstadoPuntoVenta({
    required String ruc,
    required int numeroEstablecimiento,
    required int idTipoComprobante,
    required int numeroPuntoVenta,
    required int estado,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarEstadoPuntoVenta',
        data: {
          'ruc': ruc,
          'numero_establecimiento': numeroEstablecimiento,
          'id_tipo_comprobante': idTipoComprobante,
          'numero_punto_venta': numeroPuntoVenta,
          'estado': estado,
        },
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el estado del Punto de Venta',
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
            'Error inesperado durante Actualizar Estado Punto de Venta: ${e.toString()}',
      );
    }
  }

  Future<bool> registrarPuntoVenta({required Map<String, dynamic> data}) async {
    try {
      final response = await apiClient.post(
        endpoint: '/RegistrarPuntoVenta',
        data: data,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al registrar el Punto de Venta',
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
            'Error inesperado durante Registrar Punto de Venta: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarInformacionPuntoVenta({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarPuntoVenta',
        data: data,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el Punto de Venta',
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
            'Error inesperado durante Actualizar Punto de Venta: ${e.toString()}',
      );
    }
  }
}
