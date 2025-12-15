import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/client.dart';
import '../models/client_model.dart';

/// Clients repository
class ClientsRepository {
  final DioClient _dioClient;

  ClientsRepository(this._dioClient);

  /// Get all clients
  Future<List<Client>> getClients({
    String? search,
    String? type,
    String? statut,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (type != null && type.isNotEmpty) queryParams['type'] = type;
      if (statut != null && statut.isNotEmpty) queryParams['statut'] = statut;

      final response = await _dioClient.get(
        '/clients',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data['clients'] ?? response.data;
      return data.map((json) => ClientModel.fromJson(json).toEntity()).toList();
    } on DioException catch (e) {
      throw Exception('Erreur lors de la récupération des clients: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Get client by ID
  Future<Client> getClientById(String id) async {
    try {
      final response = await _dioClient.get('/clients/$id');
      return ClientModel.fromJson(response.data['client'] ?? response.data).toEntity();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('Client non trouvé');
      }
      throw Exception('Erreur lors de la récupération du client: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Create client
  Future<Client> createClient({
    required String nom,
    required String type,
    String? adresse,
    double? latitude,
    double? longitude,
    String? contact,
    String? email,
    double? prixUnitaire,
  }) async {
    try {
      final response = await _dioClient.post(
        '/clients',
        data: {
          'nom': nom,
          'type': type,
          if (adresse != null) 'adresse': adresse,
          if (latitude != null) 'lat': latitude,
          if (longitude != null) 'lng': longitude,
          if (contact != null) 'contact': contact,
          if (email != null) 'email': email,
          if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
        },
      );

      return ClientModel.fromJson(response.data['client'] ?? response.data).toEntity();
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('Un client avec ce nom existe déjà');
      }
      throw Exception('Erreur lors de la création du client: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Update client
  Future<Client> updateClient({
    required String id,
    String? nom,
    String? type,
    String? adresse,
    double? latitude,
    double? longitude,
    String? contact,
    String? email,
    String? statut,
    double? prixUnitaire,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (nom != null) data['nom'] = nom;
      if (type != null) data['type'] = type;
      if (adresse != null) data['adresse'] = adresse;
      if (latitude != null) data['lat'] = latitude;
      if (longitude != null) data['lng'] = longitude;
      if (contact != null) data['contact'] = contact;
      if (email != null) data['email'] = email;
      if (statut != null) data['statut'] = statut;
      if (prixUnitaire != null) data['prix_unitaire'] = prixUnitaire;

      final response = await _dioClient.put('/clients/$id', data: data);
      return ClientModel.fromJson(response.data['client'] ?? response.data).toEntity();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('Client non trouvé');
      }
      throw Exception('Erreur lors de la mise à jour du client: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Delete client
  Future<void> deleteClient(String id) async {
    try {
      await _dioClient.delete('/clients/$id');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('Client non trouvé');
      }
      throw Exception('Erreur lors de la suppression du client: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }
}
