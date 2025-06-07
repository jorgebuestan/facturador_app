import 'package:equatable/equatable.dart';
import 'package:facturador_app/controller/models/user_response.dart';

class AuthResponse extends Equatable {
  final int diasExpiracion;
  final String tipoPlan;
  final int transaccionesDisponibles;
  final int transaccionesTotales;
  final int transaccionesConsumidas;
  final dynamic fechaExpiracionPlan;
  final DateTime fechaExpiracionFirma;
  final DateTime fechaEmisionFirma;
  final String autoridadCertificacion;
  final String token;
  final UserResponse user;

  const AuthResponse({
    required this.diasExpiracion,
    required this.tipoPlan,
    required this.transaccionesDisponibles,
    required this.transaccionesTotales,
    required this.transaccionesConsumidas,
    required this.fechaExpiracionPlan,
    required this.fechaExpiracionFirma,
    required this.fechaEmisionFirma,
    required this.autoridadCertificacion,
    required this.token,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      diasExpiracion: json['dias_expiracion'] ?? 0,
      tipoPlan: json['tipo_plan'] ?? '',
      transaccionesDisponibles: json['transacciones_disponibles'] ?? 0,
      transaccionesTotales: json['transacciones_totales'] ?? 0,
      transaccionesConsumidas: json['transacciones_consumidas'] ?? 0,
      fechaExpiracionPlan: json['fecha_expiracion_plan'] ?? '',
      fechaExpiracionFirma: DateTime.parse(
        json['fecha_expiracion_firma'] ?? '',
      ),
      fechaEmisionFirma: DateTime.parse(json['fecha_emision_firma'] ?? ''),
      autoridadCertificacion: json['autoridad_certificacion'] ?? '',
      token: json['token'] ?? '',
      user: UserResponse.fromJson(json['user'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dias_expiracion': diasExpiracion,
      'tipo_plan': tipoPlan,
      'transacciones_disponibles': transaccionesDisponibles,
      'transacciones_totales': transaccionesTotales,
      'transacciones_consumidas': transaccionesConsumidas,
      'fecha_expiracion_plan': fechaExpiracionPlan,
      'fecha_expiracion_firma': fechaExpiracionFirma.toIso8601String(),
      'fecha_emision_firma': fechaEmisionFirma.toIso8601String(),
      'autoridad_certificacion': autoridadCertificacion,
      'token': token,
      'user': user.toJson(),
    };
  }

  AuthResponse copyWith({
    int? diasExpiracion,
    String? tipoPlan,
    int? transaccionesDisponibles,
    int? transaccionesTotales,
    int? transaccionesConsumidas,
    dynamic fechaExpiracionPlan,
    DateTime? fechaExpiracionFirma,
    DateTime? fechaEmisionFirma,
    String? autoridadCertificacion,
    String? token,
    UserResponse? user,
  }) {
    return AuthResponse(
      diasExpiracion: diasExpiracion ?? this.diasExpiracion,
      tipoPlan: tipoPlan ?? this.tipoPlan,
      transaccionesDisponibles:
          transaccionesDisponibles ?? this.transaccionesDisponibles,
      transaccionesTotales: transaccionesTotales ?? this.transaccionesTotales,
      transaccionesConsumidas:
          transaccionesConsumidas ?? this.transaccionesConsumidas,
      fechaExpiracionPlan: fechaExpiracionPlan ?? this.fechaExpiracionPlan,
      fechaExpiracionFirma: fechaExpiracionFirma ?? this.fechaExpiracionFirma,
      fechaEmisionFirma: fechaEmisionFirma ?? this.fechaEmisionFirma,
      autoridadCertificacion:
          autoridadCertificacion ?? this.autoridadCertificacion,
      token: token ?? this.token,
      user: user ?? this.user,
    );
  }

  @override
  List<Object> get props => [
    diasExpiracion,
    tipoPlan,
    transaccionesDisponibles,
    transaccionesTotales,
    transaccionesConsumidas,
    fechaExpiracionPlan,
    fechaExpiracionFirma,
    fechaEmisionFirma,
    autoridadCertificacion,
    token,
    user,
  ];
}
