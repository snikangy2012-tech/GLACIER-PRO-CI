import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/client.dart';

/// Client card widget
class ClientCard extends StatelessWidget {
  final Client client;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ClientCard({
    super.key,
    required this.client,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and status
              Row(
                children: [
                  // Client icon based on type
                  CircleAvatar(
                    backgroundColor: _getTypeColor(client.type).withOpacity(0.2),
                    child: Icon(
                      _getTypeIcon(client.type),
                      color: _getTypeColor(client.type),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Name and type
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client.nom,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getTypeLabel(client.type),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatutColor(client.statut),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatutLabel(client.statut),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // More menu
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: AppColors.error, size: 20),
                            SizedBox(width: 8),
                            Text('Supprimer'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Details
              if (client.adresse != null)
                _buildInfoRow(
                  context,
                  Icons.location_on_outlined,
                  client.adresse!,
                ),
              if (client.contact != null)
                _buildInfoRow(
                  context,
                  Icons.phone_outlined,
                  client.contact!,
                ),
              if (client.email != null)
                _buildInfoRow(
                  context,
                  Icons.email_outlined,
                  client.email!,
                ),
              if (client.prixUnitaire != null)
                _buildInfoRow(
                  context,
                  Icons.attach_money,
                  '${client.prixUnitaire!.toStringAsFixed(0)} FCFA / cup',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'restaurant':
        return Icons.restaurant;
      case 'hotel':
        return Icons.hotel;
      case 'cafe':
        return Icons.local_cafe;
      case 'bar':
        return Icons.local_bar;
      default:
        return Icons.store;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'restaurant':
        return AppColors.secondary;
      case 'hotel':
        return AppColors.primary;
      case 'cafe':
        return Colors.brown;
      case 'bar':
        return Colors.purple;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'restaurant':
        return 'Restaurant';
      case 'hotel':
        return 'Hôtel';
      case 'cafe':
        return 'Café';
      case 'bar':
        return 'Bar';
      default:
        return type;
    }
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'actif':
        return AppColors.success;
      case 'inactif':
        return AppColors.textSecondary;
      case 'prospect':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'actif':
        return 'Actif';
      case 'inactif':
        return 'Inactif';
      case 'prospect':
        return 'Prospect';
      default:
        return statut;
    }
  }
}
