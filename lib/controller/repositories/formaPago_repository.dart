import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/formasPago_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';

class FormasPagoRepository {
  final ApiClient apiClient;

  FormasPagoRepository({required this.apiClient});

  Future<List<FormasPagoModel>> obtenerTodasFormasPago() async {
    try {
      final response = await apiClient.post(endpoint: '/ObtenerFormasPago');

      final List<dynamic> data = response['data'];
      return data
          .map((item) => FormasPagoModel.fromJson(item as Map<String, dynamic>))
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
            'Error inesperado durante Obtener Formas de Pago: ${e.toString()}',
      );
    }
  }
}
