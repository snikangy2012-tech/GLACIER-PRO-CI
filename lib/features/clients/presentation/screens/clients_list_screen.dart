import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/clients_providers.dart';
import '../widgets/client_card.dart';
import 'client_form_screen.dart';

/// Clients list screen
class ClientsListScreen extends ConsumerStatefulWidget {
  const ClientsListScreen({super.key});

  @override
  ConsumerState<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends ConsumerState<ClientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clientsState = ref.watch(clientsProvider);
    final filteredClients = clientsState.filteredClients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
            tooltip: 'Filtres',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(clientsProvider.notifier).loadClients(),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un client...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(clientsProvider.notifier).setSearchQuery('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                ref.read(clientsProvider.notifier).setSearchQuery(value);
              },
            ),
          ),

          // Active filters chips
          if (clientsState.filterType != null || clientsState.filterStatut != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  if (clientsState.filterType != null)
                    Chip(
                      label: Text('Type: ${clientsState.filterType}'),
                      onDeleted: () {
                        ref.read(clientsProvider.notifier).setFilterType(null);
                      },
                    ),
                  if (clientsState.filterStatut != null)
                    Chip(
                      label: Text('Statut: ${clientsState.filterStatut}'),
                      onDeleted: () {
                        ref.read(clientsProvider.notifier).setFilterStatut(null);
                      },
                    ),
                ],
              ),
            ),

          // Loading indicator
          if (clientsState.isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )

          // Error message
          else if (clientsState.error != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                      clientsState.error!,
                      style: const TextStyle(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.read(clientsProvider.notifier).loadClients(),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )

          // Empty state
          else if (filteredClients.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      clientsState.clients.isEmpty
                          ? 'Aucun client'
                          : 'Aucun résultat',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      clientsState.clients.isEmpty
                          ? 'Commencez par ajouter votre premier client'
                          : 'Essayez de modifier vos filtres',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[500],
                          ),
                    ),
                  ],
                ),
              ),
            )

          // Clients list
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(clientsProvider.notifier).loadClients(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredClients.length,
                  itemBuilder: (context, index) {
                    final client = filteredClients[index];
                    return ClientCard(
                      client: client,
                      onTap: () {
                        // Navigate to client details
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ClientFormScreen(client: client),
                          ),
                        );
                      },
                      onDelete: () => _confirmDelete(context, client.id, client.nom),
                    );
                  },
                ),
              ),
            ),
        ],
      ),

      // Floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ClientFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer les clients'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filter by type
            DropdownButtonFormField<String>(
              value: ref.read(clientsProvider).filterType,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: null, child: Text('Tous')),
                DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                DropdownMenuItem(value: 'hotel', child: Text('Hôtel')),
                DropdownMenuItem(value: 'cafe', child: Text('Café')),
                DropdownMenuItem(value: 'bar', child: Text('Bar')),
              ],
              onChanged: (value) {
                ref.read(clientsProvider.notifier).setFilterType(value);
              },
            ),
            const SizedBox(height: 16),

            // Filter by statut
            DropdownButtonFormField<String>(
              value: ref.read(clientsProvider).filterStatut,
              decoration: const InputDecoration(labelText: 'Statut'),
              items: const [
                DropdownMenuItem(value: null, child: Text('Tous')),
                DropdownMenuItem(value: 'actif', child: Text('Actif')),
                DropdownMenuItem(value: 'inactif', child: Text('Inactif')),
                DropdownMenuItem(value: 'prospect', child: Text('Prospect')),
              ],
              onChanged: (value) {
                ref.read(clientsProvider.notifier).setFilterStatut(value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(clientsProvider.notifier).clearFilters();
              Navigator.pop(context);
            },
            child: const Text('Effacer'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id, String nom) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le client'),
        content: Text('Voulez-vous vraiment supprimer "$nom" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ref.read(clientsProvider.notifier).deleteClient(id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Client supprimé' : 'Erreur lors de la suppression',
            ),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
}
