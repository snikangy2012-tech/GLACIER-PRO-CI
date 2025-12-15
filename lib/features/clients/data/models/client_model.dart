import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/client.dart';

part 'client_model.g.dart';

/// Client data model
@JsonSerializable()
class ClientModel {
  final String id;
  final String nom;
  final String type;
  final String? adresse;
  @JsonKey(name: 'lat')
  final double? latitude;
  @JsonKey(name: 'lng')
  final double? longitude;
  final String? contact;
  final String? email;
  final String statut;
  @JsonKey(name: 'prix_unitaire')
  final double? prixUnitaire;
  @JsonKey(name: 'created_at')
  final String createdAt;

  ClientModel({
    required this.id,
    required this.nom,
    required this.type,
    this.adresse,
    this.latitude,
    this.longitude,
    this.contact,
    this.email,
    this.statut = 'actif',
    this.prixUnitaire,
    required this.createdAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) =>
      _$ClientModelFromJson(json);

  Map<String, dynamic> toJson() => _$ClientModelToJson(this);

  /// Convert to domain entity
  Client toEntity() {
    return Client(
      id: id,
      nom: nom,
      type: type,
      adresse: adresse,
      latitude: latitude,
      longitude: longitude,
      contact: contact,
      email: email,
      statut: statut,
      prixUnitaire: prixUnitaire,
      createdAt: DateTime.parse(createdAt),
    );
  }

  /// Create from domain entity
  factory ClientModel.fromEntity(Client client) {
    return ClientModel(
      id: client.id,
      nom: client.nom,
      type: client.type,
      adresse: client.adresse,
      latitude: client.latitude,
      longitude: client.longitude,
      contact: client.contact,
      email: client.email,
      statut: client.statut,
      prixUnitaire: client.prixUnitaire,
      createdAt: client.createdAt.toIso8601String(),
    );
  }
}
