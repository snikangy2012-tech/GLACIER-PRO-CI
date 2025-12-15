import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/client.dart';
import '../providers/clients_providers.dart';

/// Client form screen (create/edit)
class ClientFormScreen extends ConsumerStatefulWidget {
  final Client? client;

  const ClientFormScreen({super.key, this.client});

  @override
  ConsumerState<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends ConsumerState<ClientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _adresseController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _prixUnitaireController = TextEditingController();

  String _selectedType = 'restaurant';
  String _selectedStatut = 'actif';

  bool get _isEditMode => widget.client != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _loadClientData();
    }
  }

  void _loadClientData() {
    final client = widget.client!;
    _nomController.text = client.nom;
    _selectedType = client.type;
    _adresseController.text = client.adresse ?? '';
    _contactController.text = client.contact ?? '';
    _emailController.text = client.email ?? '';
    _prixUnitaireController.text = client.prixUnitaire?.toString() ?? '';
    _selectedStatut = client.statut;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _prixUnitaireController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = _isEditMode
        ? await ref.read(clientsProvider.notifier).updateClient(
              id: widget.client!.id,
              nom: _nomController.text.trim(),
              type: _selectedType,
              adresse: _adresseController.text.trim().isNotEmpty
                  ? _adresseController.text.trim()
                  : null,
              contact: _contactController.text.trim().isNotEmpty
                  ? _contactController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              prixUnitaire: _prixUnitaireController.text.trim().isNotEmpty
                  ? double.tryParse(_prixUnitaireController.text.trim())
                  : null,
              statut: _selectedStatut,
            )
        : await ref.read(clientsProvider.notifier).createClient(
              nom: _nomController.text.trim(),
              type: _selectedType,
              adresse: _adresseController.text.trim().isNotEmpty
                  ? _adresseController.text.trim()
                  : null,
              contact: _contactController.text.trim().isNotEmpty
                  ? _contactController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              prixUnitaire: _prixUnitaireController.text.trim().isNotEmpty
                  ? double.tryParse(_prixUnitaireController.text.trim())
                  : null,
            );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode ? 'Client modifié avec succès' : 'Client créé avec succès',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } else {
      final error = ref.read(clientsProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Une erreur est survenue'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsState = ref.watch(clientsProvider);
    final isLoading = clientsState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Modifier le client' : 'Nouveau client'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nom
            TextFormField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom du client *',
                hintText: 'Ex: Restaurant Le Palmier',
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) => Validators.required(value, fieldName: 'Le nom'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Type
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Type d\'établissement *',
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                DropdownMenuItem(value: 'hotel', child: Text('Hôtel')),
                DropdownMenuItem(value: 'cafe', child: Text('Café')),
                DropdownMenuItem(value: 'bar', child: Text('Bar')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedType = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Adresse
            TextFormField(
              controller: _adresseController,
              decoration: const InputDecoration(
                labelText: 'Adresse',
                hintText: 'Ex: Cocody, Angré 7ème tranche',
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Contact
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                hintText: '+225 07 00 00 00 00',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  return Validators.phoneCI(value);
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'contact@restaurant.ci',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  return Validators.email(value);
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Prix unitaire
            TextFormField(
              controller: _prixUnitaireController,
              decoration: const InputDecoration(
                labelText: 'Prix unitaire (FCFA)',
                hintText: '250',
                prefixIcon: Icon(Icons.attach_money),
                suffixText: 'FCFA',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  return Validators.positiveNumber(value, fieldName: 'Le prix');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Statut (only in edit mode)
            if (_isEditMode)
              DropdownButtonFormField<String>(
                value: _selectedStatut,
                decoration: const InputDecoration(
                  labelText: 'Statut',
                  prefixIcon: Icon(Icons.flag),
                ),
                items: const [
                  DropdownMenuItem(value: 'actif', child: Text('Actif')),
                  DropdownMenuItem(value: 'inactif', child: Text('Inactif')),
                  DropdownMenuItem(value: 'prospect', child: Text('Prospect')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatut = value);
                  }
                },
              ),

            const SizedBox(height: 24),

            // Info message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.ice,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 20, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Les champs marqués d\'un * sont obligatoires',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            ElevatedButton(
              onPressed: isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      _isEditMode ? 'Modifier' : 'Créer',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
