import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/features/quotes/presentation/providers/quotes_provider.dart';
import 'package:facturier_pro/shared/models/client.dart';
import 'package:facturier_pro/shared/widgets/line_items_editor.dart';

class QuoteFormScreen extends ConsumerStatefulWidget {
  const QuoteFormScreen({super.key, this.quoteId});

  final String? quoteId;

  @override
  ConsumerState<QuoteFormScreen> createState() => _QuoteFormScreenState();
}

class _QuoteFormScreenState extends ConsumerState<QuoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _termsController = TextEditingController();
  final _globalDiscountPercentController = TextEditingController();
  final _globalDiscountAmountController = TextEditingController();

  bool _initialized = false;

  @override
  void dispose() {
    _notesController.dispose();
    _termsController.dispose();
    _globalDiscountPercentController.dispose();
    _globalDiscountAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(quoteFormProvider(widget.quoteId));
    final formNotifier = ref.read(quoteFormProvider(widget.quoteId).notifier);
    final clientsState = ref.watch(clientsProvider);
    final catalogAsync = ref.watch(catalogItemsProvider);

    // Initialize text controllers once from loaded state
    if (!_initialized && !formState.isLoading) {
      _notesController.text = formState.notes ?? '';
      _termsController.text = formState.terms ?? '';
      if (formState.globalDiscountPercent > 0) {
        _globalDiscountPercentController.text =
            formState.globalDiscountPercent.toString();
      }
      if (formState.globalDiscountAmount > 0) {
        _globalDiscountAmountController.text =
            formState.globalDiscountAmount.toString();
      }
      _initialized = true;
    }

    final isEditing = widget.quoteId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le devis' : 'Nouveau devis'),
        actions: [
          if (formState.isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: formState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Error banner ──────────────────────────────────
                  if (formState.error != null)
                    Card(
                      color: theme.colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: theme.colorScheme.onErrorContainer),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                formState.error!,
                                style: TextStyle(
                                    color:
                                        theme.colorScheme.onErrorContainer),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: formNotifier.clearError,
                              iconSize: 18,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ── Client selector ───────────────────────────────
                  Text(
                    'Client *',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ClientSelector(
                    clients: clientsState.clients,
                    selectedClientId: formState.clientId,
                    onChanged: formNotifier.setClientId,
                  ),
                  const SizedBox(height: 20),

                  // ── Dates ─────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _DateField(
                          label: "Date d'emission",
                          date: formState.issueDate,
                          onChanged: formNotifier.setIssueDate,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _DateField(
                          label: 'Date de validite',
                          date: formState.validityDate,
                          onChanged: formNotifier.setValidityDate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Line items ────────────────────────────────────
                  LineItemsEditor(
                    items: formState.lineItems,
                    onItemsChanged: formNotifier.updateLineItems,
                    catalogItems: catalogAsync.valueOrNull ?? [],
                    onPickCatalog: (index) async {
                      final items = catalogAsync.valueOrNull ?? [];
                      if (items.isEmpty) return;
                      final selected = await showCatalogPickerDialog(
                        context,
                        items: items,
                      );
                      if (selected != null) {
                        formNotifier.applyCatalogItem(index, selected);
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  // ── Global discount ───────────────────────────────
                  Text(
                    'Remise globale',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _globalDiscountPercentController,
                          decoration: const InputDecoration(
                            labelText: 'Remise (%)',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.,]')),
                          ],
                          onChanged: (v) {
                            final val = double.tryParse(
                                    v.replaceAll(',', '.')) ??
                                0;
                            formNotifier.setGlobalDiscountPercent(val);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _globalDiscountAmountController,
                          decoration: const InputDecoration(
                            labelText: 'Remise fixe',
                            suffixText: 'FCFA',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.,]')),
                          ],
                          onChanged: (v) {
                            final val = double.tryParse(
                                    v.replaceAll(',', '.')) ??
                                0;
                            formNotifier.setGlobalDiscountAmount(val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Totals display ────────────────────────────────
                  _TotalsCard(
                    subtotal: formState.totals.subtotal,
                    totalTax: formState.totals.totalTax,
                    totalDiscount: formState.totals.totalDiscount,
                    globalDiscount: formState.totals.globalDiscountAmount,
                    grandTotal: formState.totals.grandTotal,
                  ),
                  const SizedBox(height: 24),

                  // ── Notes & Terms ─────────────────────────────────
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Notes internes ou pour le client...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    onChanged: (v) => formNotifier.setNotes(v.isEmpty ? null : v),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _termsController,
                    decoration: const InputDecoration(
                      labelText: 'Conditions generales',
                      hintText: 'Conditions de paiement, garanties...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    onChanged: (v) =>
                        formNotifier.setTerms(v.isEmpty ? null : v),
                  ),
                  const SizedBox(height: 32),

                  // ── Action buttons ────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: formState.isSaving
                              ? null
                              : () => _save(formNotifier, asDraft: true),
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Brouillon'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: formState.isSaving
                              ? null
                              : () => _save(formNotifier, asDraft: false),
                          icon: const Icon(Icons.send),
                          label: const Text('Enregistrer et envoyer'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Future<void> _save(QuoteFormNotifier notifier,
      {required bool asDraft}) async {
    if (!_formKey.currentState!.validate()) return;

    final id = await notifier.save(asDraft: asDraft);
    if (id != null && mounted) {
      ref.read(quotesListProvider.notifier).loadQuotes();
      context.pop();
      if (!asDraft) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Devis envoye avec succes')),
        );
      }
    }
  }
}

// ── Client selector ─────────────────────────────────────────────────────────

class _ClientSelector extends StatelessWidget {
  const _ClientSelector({
    required this.clients,
    required this.selectedClientId,
    required this.onChanged,
  });

  final List<Client> clients;
  final String? selectedClientId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showClientPicker(context),
      child: InputDecorator(
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          isDense: true,
          suffixIcon: const Icon(Icons.arrow_drop_down),
          errorText: selectedClientId == null ? null : null,
        ),
        child: selectedClientId != null
            ? _buildSelectedClient(theme)
            : Text(
                'Selectionner un client',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }

  Widget _buildSelectedClient(ThemeData theme) {
    final client = clients.cast<Client?>().firstWhere(
          (c) => c?.id == selectedClientId,
          orElse: () => null,
        );
    if (client == null) {
      return Text(
        'Client introuvable',
        style: TextStyle(color: theme.colorScheme.error),
      );
    }
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            client.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showClientPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _ClientPickerDialog(
        clients: clients,
        selectedId: selectedClientId,
        onSelected: (id) {
          onChanged(id);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }
}

class _ClientPickerDialog extends StatefulWidget {
  const _ClientPickerDialog({
    required this.clients,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Client> clients;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  State<_ClientPickerDialog> createState() => _ClientPickerDialogState();
}

class _ClientPickerDialogState extends State<_ClientPickerDialog> {
  String _query = '';

  List<Client> get _filtered {
    if (_query.isEmpty) return widget.clients;
    final q = _query.toLowerCase();
    return widget.clients.where((c) {
      return c.name.toLowerCase().contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.phone?.contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;

    return AlertDialog(
      title: const Text('Selectionner un client'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Aucun client trouve',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (ctx, index) {
                        final client = filtered[index];
                        final isSelected = client.id == widget.selectedId;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primaryContainer,
                            child: Text(
                              client.name.isNotEmpty
                                  ? client.name[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          title: Text(client.name),
                          subtitle: client.email != null
                              ? Text(client.email!)
                              : null,
                          selected: isSelected,
                          onTap: () =>
                              widget.onSelected(client.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
      ],
    );
  }
}

// ── Date field ──────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          locale: const Locale('fr', 'FR'),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
        child: Text(date.formatShort),
      ),
    );
  }
}

// ── Totals card ─────────────────────────────────────────────────────────────

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.subtotal,
    required this.totalTax,
    required this.totalDiscount,
    required this.globalDiscount,
    required this.grandTotal,
  });

  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double globalDiscount;
  final double grandTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _TotalRow(
              label: 'Sous-total HT',
              value: subtotal.formatCurrency(),
            ),
            if (totalDiscount > 0)
              _TotalRow(
                label: 'Remises lignes',
                value: '-${totalDiscount.formatCurrency()}',
                color: theme.colorScheme.error,
              ),
            if (globalDiscount > 0)
              _TotalRow(
                label: 'Remise globale',
                value: '-${globalDiscount.formatCurrency()}',
                color: theme.colorScheme.error,
              ),
            _TotalRow(
              label: 'Total taxes',
              value: totalTax.formatCurrency(),
            ),
            const Divider(height: 16),
            _TotalRow(
              label: 'Total TTC',
              value: grandTotal.formatCurrency(),
              isBold: true,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isBold
        ? theme.textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: color)
        : theme.textTheme.bodyMedium?.copyWith(color: color);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
