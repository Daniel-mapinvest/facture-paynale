import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';

class CatalogFormScreen extends ConsumerStatefulWidget {
  final String? itemId;

  const CatalogFormScreen({super.key, this.itemId});

  @override
  ConsumerState<CatalogFormScreen> createState() => _CatalogFormScreenState();
}

class _CatalogFormScreenState extends ConsumerState<CatalogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _taxRateController = TextEditingController();
  final _referenceController = TextEditingController();

  String _itemType = 'product';
  String _unit = 'unit';
  bool _isLoading = false;
  bool _isEditing = false;
  CatalogItem? _existingItem;

  bool get isEditMode => widget.itemId != null;

  static const _unitOptions = [
    ('unit', 'Unité'),
    ('hour', 'Heure'),
    ('day', 'Jour'),
    ('kg', 'Kilogramme (kg)'),
    ('m', 'Mètre (m)'),
    ('m2', 'Mètre carré (m²)'),
    ('lot', 'Forfait'),
  ];

  @override
  void initState() {
    super.initState();
    _taxRateController.text = '19.25';
    if (isEditMode) {
      _loadItem();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _loadItem() {
    final item =
        ref.read(catalogProvider.notifier).getItemById(widget.itemId!);
    if (item != null) {
      _populateForm(item);
    } else {
      _fetchItem();
    }
  }

  Future<void> _fetchItem() async {
    setState(() => _isLoading = true);
    try {
      final response = await Supabase.instance.client
          .from('catalog_items')
          .select()
          .eq('id', widget.itemId!)
          .single();
      final item = CatalogItem.fromJson(response);
      _populateForm(item);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Impossible de charger l\'article.'),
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

  void _populateForm(CatalogItem item) {
    _existingItem = item;
    _nameController.text = item.name;
    _descriptionController.text = item.description ?? '';
    _unitPriceController.text = item.unitPrice.toString();
    _taxRateController.text = item.defaultTaxRate.toString();
    _referenceController.text = item.sku ?? '';
    setState(() {
      _itemType = item.itemType;
      _unit = item.unit ?? 'unit';
      _isEditing = true;
    });
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final now = DateTime.now().toIso8601String();
    final unitPrice = double.tryParse(
            _unitPriceController.text.trim().replaceAll(',', '.')) ??
        0;
    final taxRate = double.tryParse(
            _taxRateController.text.trim().replaceAll(',', '.')) ??
        0;

    final data = <String, dynamic>{
      'name': _nameController.text.trim(),
      'item_type': _itemType,
      'description': _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      'unit_price': unitPrice,
      'unit': _unit,
      'default_tax_rate': taxRate,
      'sku': _referenceController.text.trim().isEmpty
          ? null
          : _referenceController.text.trim(),
      'updated_at': now,
    };

    try {
      final notifier = ref.read(catalogProvider.notifier);
      CatalogItem? result;

      if (isEditMode && _existingItem != null) {
        result = await notifier.updateItem(widget.itemId!, data);
      } else {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) {
          throw const _FormException('Session expirée. Reconnectez-vous.');
        }

        final profileResponse = await Supabase.instance.client
            .from('profiles')
            .select('company_id')
            .eq('id', userId)
            .single();
        final companyId = profileResponse['company_id'] as String?;
        if (companyId == null) {
          throw const _FormException(
            'Aucune entreprise associée à votre compte. '
            'Terminez la configuration de votre entreprise avant de créer un article.',
          );
        }

        data['id'] = const Uuid().v4();
        data['company_id'] = companyId;
        data['is_active'] = true;
        data['created_at'] = now;

        result = await notifier.createItem(data);
      }

      if (!mounted) return;

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditMode
                  ? 'Article mis à jour avec succès.'
                  : 'Article créé avec succès.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      } else {
        // createItem/updateItem ont échoué : l'erreur réelle est dans le provider.
        final error = ref.read(catalogProvider).error ??
            'Échec de l\'enregistrement de l\'article.';
        _showError(error);
      }
    } on _FormException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Une erreur est survenue : $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Modifier l\'article' : 'Nouvel article'),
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
                        // ── Item type ───────────────────────────────
                        Text(
                          'Type d\'article',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'product',
                              label: Text('Produit'),
                              icon: Icon(Icons.inventory_2_outlined),
                            ),
                            ButtonSegment(
                              value: 'service',
                              label: Text('Service'),
                              icon: Icon(Icons.miscellaneous_services_outlined),
                            ),
                          ],
                          selected: {_itemType},
                          onSelectionChanged: (values) {
                            setState(() {
                              _itemType = values.first;
                              // Default unit for services
                              if (_itemType == 'service' && _unit == 'unit') {
                                _unit = 'hour';
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Informations ───────────────────
                        _SectionHeader(
                          icon: Icons.info_outlined,
                          title: 'Informations',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: 'Nom de l\'article *',
                            hintText: _itemType == 'product'
                                ? 'Ex: Clavier sans fil'
                                : 'Ex: Consultation technique',
                            prefixIcon: Icon(
                              _itemType == 'product'
                                  ? Icons.inventory_2_outlined
                                  : Icons.miscellaneous_services_outlined,
                            ),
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
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'Description détaillée de l\'article...',
                            prefixIcon: Icon(Icons.description_outlined),
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _referenceController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Référence / SKU',
                            hintText: 'Ex: PRD-001',
                            prefixIcon: Icon(Icons.qr_code_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Section: Tarification ───────────────────
                        _SectionHeader(
                          icon: Icons.payments_outlined,
                          title: 'Tarification',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Unit price
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _unitPriceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[\d.,]'),
                                  ),
                                ],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Prix unitaire *',
                                  hintText: '0',
                                  prefixIcon: Icon(Icons.attach_money_outlined),
                                  border: OutlineInputBorder(),
                                  suffixText: 'FCFA',
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Le prix est obligatoire';
                                  }
                                  final price = double.tryParse(
                                      value.trim().replaceAll(',', '.'));
                                  if (price == null || price < 0) {
                                    return 'Prix invalide';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Unit dropdown
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                value: _unit,
                                decoration: const InputDecoration(
                                  labelText: 'Unité',
                                  prefixIcon: Icon(Icons.straighten_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                items: _unitOptions.map((option) {
                                  return DropdownMenuItem(
                                    value: option.$1,
                                    child: Text(option.$2),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _unit = value);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _taxRateController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\d.,]'),
                            ),
                          ],
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Taux de taxe (%)',
                            hintText: '19.25',
                            prefixIcon: Icon(Icons.percent_outlined),
                            border: OutlineInputBorder(),
                            suffixText: '%',
                          ),
                          validator: (value) {
                            if (value != null && value.trim().isNotEmpty) {
                              final rate = double.tryParse(
                                  value.trim().replaceAll(',', '.'));
                              if (rate == null || rate < 0 || rate > 100) {
                                return 'Taux invalide (0-100)';
                              }
                            }
                            return null;
                          },
                        ),

                        // ── Quick tax rate chips ────────────────────
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [0.0, 5.5, 10.0, 19.25, 20.0]
                              .map(
                                (rate) => ActionChip(
                                  label: Text('${rate.toString()} %'),
                                  onPressed: () {
                                    _taxRateController.text = rate.toString();
                                  },
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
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

// ── Form-level validation exception (message prêt à afficher) ───────────────

class _FormException implements Exception {
  final String message;
  const _FormException(this.message);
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
