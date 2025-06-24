import 'dart:convert';

import 'package:facturador_app/controller/models/user_response.dart';

class PerfilResponse {
  final int id;
  final int idUsuario;
  final String ruc;
  final String apellidos;
  final String nombres;
  final String razonSocial;
  final int obligadoContabilidad;
  final int idTipoContribuyente;
  final int idTipoRegimen;
  final String direccion;
  final String direccionSucursal;
  final String telefono;
  final String email;
  final String firmaElectronica;
  final String claveFirma;
  final int contribuyenteEspecial;
  final String emailComprobanteElectronico;
  final int idTipoAmbiente;
  final int imprimirTicket;
  final int autorizarComprobantesAutomaticamente;
  final String logo;
  final int estado;
  final int idTipoPlan;
  final int idTipoRegistro;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserResponse user;

  PerfilResponse({
    required this.id,
    required this.idUsuario,
    required this.ruc,
    required this.apellidos,
    required this.nombres,
    required this.razonSocial,
    required this.obligadoContabilidad,
    required this.idTipoContribuyente,
    required this.idTipoRegimen,
    required this.direccion,
    required this.direccionSucursal,
    required this.telefono,
    required this.email,
    required this.firmaElectronica,
    required this.claveFirma,
    required this.contribuyenteEspecial,
    required this.emailComprobanteElectronico,
    required this.idTipoAmbiente,
    required this.imprimirTicket,
    required this.autorizarComprobantesAutomaticamente,
    required this.logo,
    required this.estado,
    required this.idTipoPlan,
    required this.idTipoRegistro,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  PerfilResponse copyWith({
    int? id,
    int? idUsuario,
    String? ruc,
    String? apellidos,
    String? nombres,
    String? razonSocial,
    int? obligadoContabilidad,
    int? idTipoContribuyente,
    int? idTipoRegimen,
    String? direccion,
    String? direccionSucursal,
    String? telefono,
    String? email,
    String? firmaElectronica,
    String? claveFirma,
    int? contribuyenteEspecial,
    String? emailComprobanteElectronico,
    int? idTipoAmbiente,
    int? imprimirTicket,
    int? autorizarComprobantesAutomaticamente,
    String? logo,
    int? estado,
    int? idTipoPlan,
    int? idTipoRegistro,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserResponse? user,
  }) => PerfilResponse(
    id: id ?? this.id,
    idUsuario: idUsuario ?? this.idUsuario,
    ruc: ruc ?? this.ruc,
    apellidos: apellidos ?? this.apellidos,
    nombres: nombres ?? this.nombres,
    razonSocial: razonSocial ?? this.razonSocial,
    obligadoContabilidad: obligadoContabilidad ?? this.obligadoContabilidad,
    idTipoContribuyente: idTipoContribuyente ?? this.idTipoContribuyente,
    idTipoRegimen: idTipoRegimen ?? this.idTipoRegimen,
    direccion: direccion ?? this.direccion,
    direccionSucursal: direccionSucursal ?? this.direccionSucursal,
    telefono: telefono ?? this.telefono,
    email: email ?? this.email,
    firmaElectronica: firmaElectronica ?? this.firmaElectronica,
    claveFirma: claveFirma ?? this.claveFirma,
    contribuyenteEspecial: contribuyenteEspecial ?? this.contribuyenteEspecial,
    emailComprobanteElectronico:
        emailComprobanteElectronico ?? this.emailComprobanteElectronico,
    idTipoAmbiente: idTipoAmbiente ?? this.idTipoAmbiente,
    imprimirTicket: imprimirTicket ?? this.imprimirTicket,
    autorizarComprobantesAutomaticamente:
        autorizarComprobantesAutomaticamente ??
        this.autorizarComprobantesAutomaticamente,
    logo: logo ?? this.logo,
    estado: estado ?? this.estado,
    idTipoPlan: idTipoPlan ?? this.idTipoPlan,
    idTipoRegistro: idTipoRegistro ?? this.idTipoRegistro,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    user: user ?? this.user,
  );

  factory PerfilResponse.fromJson(String str) =>
      PerfilResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PerfilResponse.fromMap(Map<String, dynamic> json) => PerfilResponse(
    id: json["id"],
    idUsuario: json["id_usuario"],
    ruc: json["ruc"],
    apellidos: json["apellidos"],
    nombres: json["nombres"],
    razonSocial: json["razon_social"],
    obligadoContabilidad: json["obligado_contabilidad"],
    idTipoContribuyente: json["id_tipo_contribuyente"],
    idTipoRegimen: json["id_tipo_regimen"],
    direccion: json["direccion"],
    direccionSucursal: json["direccion_sucursal"],
    telefono: json["telefono"],
    email: json["email"],
    firmaElectronica: json["firma_electronica"],
    claveFirma: json["clave_firma"],
    contribuyenteEspecial: json["contribuyente_especial"],
    emailComprobanteElectronico: json["email_comprobante_electronico"],
    idTipoAmbiente: json["id_tipo_ambiente"],
    imprimirTicket: json["imprimir_ticket"],
    autorizarComprobantesAutomaticamente:
        json["autorizar_comprobantes_automaticamente"],
    logo: json["logo"],
    estado: json["estado"],
    idTipoPlan: json["id_tipo_plan"],
    idTipoRegistro: json["id_tipo_registro"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    user: UserResponse.fromJson(json["user"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "id_usuario": idUsuario,
    "ruc": ruc,
    "apellidos": apellidos,
    "nombres": nombres,
    "razon_social": razonSocial,
    "obligado_contabilidad": obligadoContabilidad,
    "id_tipo_contribuyente": idTipoContribuyente,
    "id_tipo_regimen": idTipoRegimen,
    "direccion": direccion,
    "direccion_sucursal": direccionSucursal,
    "telefono": telefono,
    "email": email,
    "firma_electronica": firmaElectronica,
    "clave_firma": claveFirma,
    "contribuyente_especial": contribuyenteEspecial,
    "email_comprobante_electronico": emailComprobanteElectronico,
    "id_tipo_ambiente": idTipoAmbiente,
    "imprimir_ticket": imprimirTicket,
    "autorizar_comprobantes_automaticamente":
        autorizarComprobantesAutomaticamente,
    "logo": logo,
    "estado": estado,
    "id_tipo_plan": idTipoPlan,
    "id_tipo_registro": idTipoRegistro,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "user": user.toJson(),
  };
}
