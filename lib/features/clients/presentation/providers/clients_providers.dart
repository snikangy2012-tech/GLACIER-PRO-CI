import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/clients_repository.dart';
import '../../domain/entities/client.dart';

/// ClientsRepository provider
final clientsRepositoryProvider = Provider<ClientsRepository>((ref) {
  return ClientsRepository(ref.read(dioClientProvider));
});

/// Clients state
class ClientsState {
  final List<Client> clients;
  final bool isLoading;
  final String? error;
  final String? searchQuery;
  final String? filterType;
  final String? filterStatut;

  ClientsState({
    this.clients = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery,
    this.filterType,
    this.filterStatut,
  });

  ClientsState copyWith({
    List<Client>? clients,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? filterType,
    String? filterStatut,
  }) {
    return ClientsState(
      clients: clients ?? this.clients,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
      filterStatut: filterStatut ?? this.filterStatut,
    );
  }

  /// Get filtered clients
  List<Client> get filteredClients {
    var filtered = clients;

    // Filter by type
    if (filterType != null && filterType!.isNotEmpty) {
      filtered = filtered.where((c) => c.type == filterType).toList();
    }

    // Filter by statut
    if (filterStatut != null && filterStatut!.isNotEmpty) {
      filtered = filtered.where((c) => c.statut == filterStatut).toList();
    }

    // Filter by search query
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      filtered = filtered.where((c) {
        return c.nom.toLowerCase().contains(query) ||
            (c.adresse?.toLowerCase().contains(query) ?? false) ||
            (c.contact?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }
}

/// Clients notifier
class ClientsNotifier extends StateNotifier<ClientsState> {
  final ClientsRepository _repository;

  ClientsNotifier(this._repository) : super(ClientsState()) {
    loadClients();
  }

  /// Load all clients
  Future<void> loadClients() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final clients = await _repository.getClients();
      state = state.copyWith(
        clients: clients,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  /// Create client
  Future<bool> createClient({
    required String nom,
    required String type,
    String? adresse,
    double? latitude,
    double? longitude,
    String? contact,
    String? email,
    double? prixUnitaire,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newClient = await _repository.createClient(
        nom: nom,
        type: type,
        adresse: adresse,
        latitude: latitude,
        longitude: longitude,
        contact: contact,
        email: email,
        prixUnitaire: prixUnitaire,
      );

      state = state.copyWith(
        clients: [...state.clients, newClient],
        isLoading: false,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  /// Update client
  Future<bool> updateClient({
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
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedClient = await _repository.updateClient(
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
      );

      final updatedClients = state.clients.map((c) {
        return c.id == id ? updatedClient : c;
      }).toList();

      state = state.copyWith(
        clients: updatedClients,
        isLoading: false,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  /// Delete client
  Future<bool> deleteClient(String id) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.deleteClient(id);

      final updatedClients = state.clients.where((c) => c.id != id).toList();

      state = state.copyWith(
        clients: updatedClients,
        isLoading: false,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  /// Set search query
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Set filter type
  void setFilterType(String? type) {
    state = state.copyWith(filterType: type);
  }

  /// Set filter statut
  void setFilterStatut(String? statut) {
    state = state.copyWith(filterStatut: statut);
  }

  /// Clear filters
  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      filterType: '',
      filterStatut: '',
    );
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Clients provider
final clientsProvider = StateNotifierProvider<ClientsNotifier, ClientsState>((ref) {
  return ClientsNotifier(ref.read(clientsRepositoryProvider));
});
