import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// User data model
@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String role;
  final String nom;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.nom,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, role: $role, nom: $nom)';
  }
}
