import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/actividadEco_response.dart';
import 'package:facturador_app/controller/models/cantones_response.dart';
import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/controller/models/provincias_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:facturador_app/core/utils/parseApiResponse.dart';

class EstablecimientoRepository {
  final ApiClient apiClient;
  EstablecimientoRepository({required this.apiClient});

  Future<List<EstablecimientoModel>> obtenerEstablecimientos({
    required String ruc,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerEstablecimientos',
        data: {'ruc': ruc},
      );

      final establecimientosResponse = parseApiResponse<EstablecimientoModel>(
        response,
        (json) => EstablecimientoModel.fromJson(json),
      );
      return establecimientosResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado durante Obtener Establecimientos: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarEstadoEstablecimiento({
    required String ruc,
    required int numero,
    required int estado,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarEstadoEstablecimiento',
        data: {'ruc': ruc, 'numero_establecimiento': numero, 'estado': estado},
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el estado del establecimiento',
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

  Future<List<ProvinciasModel>> obtenerProvincias() async {
    try {
      final response = await apiClient.post(endpoint: '/ObtenerProvincias');
      final provinciasResponse = parseApiResponse<ProvinciasModel>(
        response,
        (json) => ProvinciasModel.fromJson(json),
      );
      return provinciasResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Obtener Provincias: ${e.toString()}',
      );
    }
  }

  Future<List<CantonesModel>> obtenerCantones() async {
    try {
      final response = await apiClient.post(endpoint: '/ObtenerCantones');
      final cantonesResponse = parseApiResponse<CantonesModel>(
        response,
        (json) => CantonesModel.fromJson(json),
      );
      return cantonesResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado durante Obtener Cantones por Provincia: ${e.toString()}',
      );
    }
  }

  Future<List<ActividadesEconModel>> obtenerActividadEcon({
    required String ruc,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerActividadesEconomicas',
      );

      final establecimientosResponse = parseApiResponse<ActividadesEconModel>(
        response,
        (json) => ActividadesEconModel.fromJson(json),
      );
      return establecimientosResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message:
            'Error inesperado durante Obtener Establecimientos por RUC: ${e.toString()}',
      );
    }
  }

  Future<bool> crearEstablecimiento({
    required Map<String, dynamic> establecimiento,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/RegistrarEstablecimiento',
        data: establecimiento,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al crear el establecimiento',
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
            'Error inesperado durante Crear Establecimiento: ${e.toString()}',
      );
    }
  }

  Future<bool> actualizarEstablecimiento({
    required Map<String, dynamic> establecimiento,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ActualizarEstablecimiento',
        data: establecimiento,
      );
      if (response['CodigoError'] != 200) {
        throw ServerException(
          message:
              response['DescripcionError'] ??
              'Error al actualizar el establecimiento',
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
            'Error inesperado durante Actualizar Establecimiento: ${e.toString()}',
      );
    }
  }
}
