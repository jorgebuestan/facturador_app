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
      return puntosVentasResponse;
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
}
