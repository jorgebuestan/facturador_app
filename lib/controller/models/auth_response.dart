import 'dart:convert';

AuthResponse authResponseFromJson(String str) =>
    AuthResponse.fromJson(json.decode(str));

String authResponseToJson(AuthResponse data) => json.encode(data.toJson());

class AuthResponse {
  int codigoError;
  String descripcionError;
  int diasExpiracion;
  String tipoPlan;
  dynamic transaccionesDisponibles;
  int transaccionesTotales;
  int transaccionesConsumidas;
  dynamic fechaExpiracionPlan;
  DateTime fechaExpiracionFirma;
  DateTime fechaEmisionFirma;
  String autoridadCertificacion;
  String token;

  AuthResponse({
    required this.codigoError,
    required this.descripcionError,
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
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    codigoError: json["CodigoError"],
    descripcionError: json["DescripcionError"],
    diasExpiracion: json["dias_expiracion"],
    tipoPlan: json["tipo_plan"],
    transaccionesDisponibles: json["transacciones_disponibles"],
    transaccionesTotales: json["transacciones_totales"],
    transaccionesConsumidas: json["transacciones_consumidas"],
    fechaExpiracionPlan: json["fecha_expiracion_plan"],
    fechaExpiracionFirma: DateTime.parse(json["fecha_expiracion_firma"]),
    fechaEmisionFirma: DateTime.parse(json["fecha_emision_firma"]),
    autoridadCertificacion: json["autoridad_certificacion"],
    token: json["token"],
  );

  Map<String, dynamic> toJson() => {
    "CodigoError": codigoError,
    "DescripcionError": descripcionError,
    "dias_expiracion": diasExpiracion,
    "tipo_plan": tipoPlan,
    "transacciones_disponibles": transaccionesDisponibles,
    "transacciones_totales": transaccionesTotales,
    "transacciones_consumidas": transaccionesConsumidas,
    "fecha_expiracion_plan": fechaExpiracionPlan,
    "fecha_expiracion_firma":
        "${fechaExpiracionFirma.year.toString().padLeft(4, '0')}-${fechaExpiracionFirma.month.toString().padLeft(2, '0')}-${fechaExpiracionFirma.day.toString().padLeft(2, '0')}",
    "fecha_emision_firma":
        "${fechaEmisionFirma.year.toString().padLeft(4, '0')}-${fechaEmisionFirma.month.toString().padLeft(2, '0')}-${fechaEmisionFirma.day.toString().padLeft(2, '0')}",
    "autoridad_certificacion": autoridadCertificacion,
    "token": token,
  };
}
