import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/shared/models/client.dart';

class ClientFormScreen extends ConsumerStatefulWidget {
  final String? clientId;

  const ClientFormScreen({super.key, this.clientId});

  @override
  ConsumerState<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends ConsumerState<ClientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _notesController = TextEditingController();

  String _clientType = 'individual';
  bool _isLoading = false;
  bool _isEditing = false;
  Client? _existingClient;

  bool get isEditMode => widget.clientId != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _loadClient();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _taxIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadClient() {
    final client =
        ref.read(clientsProvider.notifier).getClientById(widget.clientId!);
    if (client != null) {
      _populateForm(client);
    } else {
      // Fetch from Supabase if not in local state
      _fetchClient();
    }
  }

  Future<void> _fetchClient() async {
    setState(() => _isLoading = true);
    try {
      final response = await Supabase.instance.client
          .from('clients')
          .select()
          .eq('id', widget.clientId!)
          .single();
      final client = Client.fromJson(response);
      _populateForm(client);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Impossible de charger le client.'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _populateForm(Client client) {
    _existingClient = client;
    _nameController.text = client.name;
    _contactNameController.text = client.contactName ?? '';
    _emailController.text = client.email ?? '';
    _phoneController.text = client.phone ?? '';
    _addressController.text = client.address ?? '';
    _cityController.text = client.city ?? '';
    _countryController.text = client.country ?? '';
    _taxIdController.text = client.taxId ?? '';
    _notesController.text = client.notes ?? '';
    setState(() {
      _clientType = client.clientType;
      _isEditing = true;
    });
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final now = DateTime.now().toIso8601String();
    final data = <String, dynamic>{
      'name': _nameController.text.trim(),
      'client_type': _clientType,
      'contact_name': _contactNameController.text.trim().isEmpty
          ? null
          : _contactNameController.text.trim(),
      'email': _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      'address': _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      'city': _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      'country': _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
      'tax_id': _taxIdController.text.trim().isEmpty
          ? null
          : _taxIdController.text.trim(),
      'notes': _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      'updated_at': now,
    };

    try {
      if (isEditMode && _existingClient != null) {
        final result = await ref
            .read(clientsProvider.notifier)
            .updateClient(widget.clientId!, data);
        if (result != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client mis à jour avec succès.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.pop();
        }
      } else {
        // Get current user's company ID
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) return;

        // Fetch the company_id for this user
        final profileResponse = await Supabase.instance.client
            .from('profiles')
            .select('company_id')
            .eq('id', userId)
            .single();
        final companyId = profileResponse['company_id'] as String?;
        if (companyId == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Veuillez d\'abord créer votre entreprise dans Paramètres.'),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }

        data['id'] = const Uuid().v4();
        data['company_id'] = companyId;
        data['is_active'] = true;
        data['created_at'] = now;

        final result =
            await ref.read(clientsProvider.notifier).createClient(data);
        if (result != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client créé avec succès.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Modifier client' : 'Nouveau client'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: _isLoading ? null : _onSave,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Enregistrer'),
            ),
          ),
        ],
      ),
      body: _isLoading && !_isEditing && isEditMode
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Client type ─────────────────────────────
                        Text(
                          'Type de client',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'individual',
                              label: Text('Particulier'),
                              icon: Icon(Icons.person_outlined),
                            ),
                            ButtonSegment(
                              value: 'company',
                              label: Text('Entreprise'),
                              icon: Icon(Icons.business_outlined),
                            ),
                          ],
                          selected: {_clientType},
                          onSelectionChanged: (values) {
                            setState(() => _clientType = values.first);
                          },
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Informations générales ─────────
                        _SectionHeader(
                          icon: Icons.info_outlined,
                          title: 'Informations générales',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: _clientType == 'company'
                                ? 'Raison sociale *'
                                : 'Nom complet *',
                            hintText: _clientType == 'company'
                                ? 'Ex: SARL Dupont & Fils'
                                : 'Ex: Jean Dupont',
                            prefixIcon: const Icon(Icons.badge_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Le nom est obligatoire';
                            }
                            if (value.trim().length < 2) {
                              return 'Le nom doit contenir au moins 2 caractères';
                            }
                            return null;
                          },
                        ),
                        if (_clientType == 'company') ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contactNameController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nom du contact',
                              hintText: 'Ex: Jean Dupont',
                              prefixIcon: Icon(Icons.person_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _taxIdController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'N° fiscal / SIRET',
                            hintText: 'Ex: 12345678901234',
                            prefixIcon: Icon(Icons.numbers_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Coordonnées ────────────────────
                        _SectionHeader(
                          icon: Icons.contact_phone_outlined,
                          title: 'Coordonnées',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail',
                            hintText: 'Ex: contact@exemple.com',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value != null && value.trim().isNotEmpty) {
                              final emailRegex = RegExp(
                                r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                              );
                              if (!emailRegex.hasMatch(value.trim())) {
                                return 'Veuillez entrer une adresse e-mail valide';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Téléphone',
                            hintText: 'Ex: +237 6XX XXX XXX',
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Adresse ────────────────────────
                        _SectionHeader(
                          icon: Icons.location_on_outlined,
                          title: 'Adresse',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Adresse',
                            hintText: 'Ex: 123 Rue de la Paix',
                            prefixIcon: Icon(Icons.home_outlined),
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cityController,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Ville',
                                  hintText: 'Ex: Douala',
                                  prefixIcon: Icon(Icons.location_city_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _countryController,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Pays',
                                  hintText: 'Ex: Cameroun',
                                  prefixIcon: Icon(Icons.flag_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Notes ──────────────────────────
                        _SectionHeader(
                          icon: Icons.notes_outlined,
                          title: 'Notes',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Notes internes',
                            hintText:
                                'Informations complémentaires sur ce client...',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Divider(color: colorScheme.outlineVariant),
        ),
      ],
    );
  }
}
