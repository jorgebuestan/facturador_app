import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/establecimiento_response.dart';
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
}
