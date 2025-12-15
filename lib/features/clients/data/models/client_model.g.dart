// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientModel _$ClientModelFromJson(Map<String, dynamic> json) => ClientModel(
      id: json['id'] as String,
      nom: json['nom'] as String,
      type: json['type'] as String,
      adresse: json['adresse'] as String?,
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lng'] as num?)?.toDouble(),
      contact: json['contact'] as String?,
      email: json['email'] as String?,
      statut: json['statut'] as String? ?? 'actif',
      prixUnitaire: (json['prix_unitaire'] as num?)?.toDouble(),
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$ClientModelToJson(ClientModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nom': instance.nom,
      'type': instance.type,
      'adresse': instance.adresse,
      'lat': instance.latitude,
      'lng': instance.longitude,
      'contact': instance.contact,
      'email': instance.email,
      'statut': instance.statut,
      'prix_unitaire': instance.prixUnitaire,
      'created_at': instance.createdAt,
    };
