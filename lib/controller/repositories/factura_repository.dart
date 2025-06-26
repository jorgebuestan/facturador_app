import 'dart:convert';

import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:facturador_app/core/utils/parseApiResponse.dart';
import 'package:logger/web.dart';

class FacturaRepository {
  final ApiClient apiClient;

  FacturaRepository({required this.apiClient});

  Future<bool> registrarFactura({
    required Map<String, dynamic> facturaData,
  }) async {
    try {
      final ruc = facturaData['ruc'];

      Logger().i('Registrar factura para RUC: ${json.encode(facturaData)}');

      // 1. Crear factura
      final response = await apiClient.post(
        endpoint: '/CrearFactura',
        data: facturaData,
      );

      _validarRespuesta(response, 'Error al registrar la factura');

      final factura = response['data']['factura'];

      // 2. Firmar factura (acción: 1)
      await _procesarFactura(
        ruc: ruc,
        factura: factura,
        accion: 1,
        mensajeError: 'Error al firmar la factura',
      );

      // 3. Enviar al SRI (acción: 2)
      await _procesarFactura(
        ruc: ruc,
        factura: factura,
        accion: 2,
        mensajeError: 'Error al enviar la factura al SRI',
      );

      return true;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante la facturacion: ${e.toString()}',
      );
    }
  }

  Future<void> _procesarFactura({
    required String ruc,
    required Map<String, dynamic> factura,
    required int accion,
    required String mensajeError,
  }) async {
    final data = {
      "ruc": ruc,
      "numero_establecimiento": factura['numero_establecimiento'],
      "numero_punto_venta": factura['numero_punto_venta'],
      "numero_secuencial": factura['secuencia'],
      "accion": accion,
    };

    final response = await apiClient.post(
      endpoint: '/ProcesarFactura',
      data: data,
    );
    _validarRespuesta(response, mensajeError);
  }

  void _validarRespuesta(Map<String, dynamic> response, String mensajeBase) {
    if (response['CodigoError'] != 200) {
      throw ServerFailure(
        message:
            '$mensajeBase: ${response['DescripcionError']} (${response['message']})',
      );
    }
  }

  Future<List<FacturaListadoModel>> obtenerFacturas({
    required String ruc,
    String? fechaInicio,
    String? fechaFin,
    int? estado,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'ruc': ruc,
        'fecha_inicial': fechaInicio ?? '',
        'fecha_final': fechaFin ?? '',
      };
      if (estado != 0) {
        data['estado'] = estado;
      }

      final response = await apiClient.post(
        endpoint: '/BuscarFacturas',
        data: data,
      );
      final facturasResponse = parseApiResponse<FacturaListadoModel>(
        response,
        (json) => FacturaListadoModel.fromJson(json),
      );
      return facturasResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante Obtener Facturas: ${e.toString()}',
      );
    }
  }

  Future<String> obtenerRide({
    required String ruc,
    required int tipoComprobante,
    required String numeroEstablecimiento,
    required String numeroPuntoVenta,
    required String secuencia,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerRide',
        data: {
          'ruc': ruc,
          'id_tipo_comprobante': tipoComprobante,
          'numero_establecimiento': numeroEstablecimiento,
          'numero_punto_venta': numeroPuntoVenta,
          'numero_secuencial': secuencia,
        },
      );

      if (response['CodigoError'] != 200) {
        throw ServerFailure(
          message: 'Error al obtener RIDE: ${response['DescripcionError']}',
        );
      }

      return response['message'];
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado al obtener RIDE: ${e.toString()}',
      );
    }
  }

  Future<Map<String, dynamic>> obtenerDetalleFactura({
    required String ruc,
    required String numeroEstablecimiento,
    required String numeroPuntoVenta,
    required String secuencia,
  }) async {
    try {
      final response = await apiClient.post(
        endpoint: '/ObtenerDetalleFactura',
        data: {
          'ruc': ruc,
          'numero_establecimiento': numeroEstablecimiento,
          'numero_punto_venta': numeroPuntoVenta,
          'numero_secuencial': secuencia,
        },
      );

      if (response['CodigoError'] != 200) {
        throw ServerFailure(
          message:
              'Error al obtener factura por ID: ${response['DescripcionError']}',
        );
      }

      return response;
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado al obtener factura por ID: ${e.toString()}',
      );
    }
  }
}
