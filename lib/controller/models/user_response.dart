import 'package:equatable/equatable.dart';

class UserResponse extends Equatable {
  final int id;
  final String name;
  final String email;
  final String ruc;

  const UserResponse({
    required this.id,
    required this.name,
    required this.email,
    required this.ruc,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      ruc: json['ruc'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'ruc': ruc};
  }

  UserResponse copyWith({int? id, String? name, String? email, String? ruc}) {
    return UserResponse(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      ruc: ruc ?? this.ruc,
    );
  }

  @override
  List<Object> get props => [id, name, email, ruc];
}
