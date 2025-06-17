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
}
