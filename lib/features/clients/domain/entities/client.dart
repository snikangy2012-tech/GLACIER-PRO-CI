import 'package:equatable/equatable.dart';

/// Client entity (domain layer)
class Client extends Equatable {
  final String id;
  final String nom;
  final String type; // restaurant, hotel, cafe, bar
  final String? adresse;
  final double? latitude;
  final double? longitude;
  final String? contact;
  final String? email;
  final String statut; // actif, inactif, prospect
  final double? prixUnitaire;
  final DateTime createdAt;

  const Client({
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

  @override
  List<Object?> get props => [
        id,
        nom,
        type,
        adresse,
        latitude,
        longitude,
        contact,
        email,
        statut,
        prixUnitaire,
        createdAt,
      ];
}
