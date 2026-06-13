import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/features/documents/presentation/providers/documents_provider.dart';
import 'package:facturier_pro/features/quotes/presentation/providers/quotes_provider.dart'
    show catalogItemsProvider;
import 'package:facturier_pro/shared/models/business_document.dart';
import 'package:facturier_pro/shared/models/client.dart';
import 'package:facturier_pro/shared/widgets/line_items_editor.dart';

class DocumentFormScreen extends ConsumerStatefulWidget {
  const DocumentFormScreen({super.key, required this.kind, this.documentId});

  final String kind;
  final String? documentId;

  @override
  ConsumerState<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends ConsumerState<DocumentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _termsController = TextEditingController();
  final _discountPercentController = TextEditingController();
  final _discountAmountController = TextEditingController();
  bool _initialized = false;

  DocumentFormKey get _key => (kind: widget.kind, id: widget.documentId);

  @override
  void dispose() {
    _notesController.dispose();
    _termsController.dispose();
    _discountPercentController.dispose();
    _discountAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(documentFormProvider(_key));
    final formNotifier = ref.read(documentFormProvider(_key).notifier);
    final clientsState = ref.watch(clientsProvider);
    final catalogAsync = ref.watch(catalogItemsProvider);

    if (!_initialized && !formState.isLoading) {
      _notesController.text = formState.notes ?? '';
      _termsController.text = formState.terms ?? '';
      if (formState.globalDiscountPercent > 0) {
        _discountPercentController.text =
            formState.globalDiscountPercent.toString();
      }
      if (formState.globalDiscountAmount > 0) {
        _discountAmountController.text =
            formState.globalDiscountAmount.toString();
      }
      _initialized = true;
    }

    final isEditing = widget.documentId != null;
    final label = DocumentKind.label(widget.kind);
    final dueLabel = widget.kind == DocumentKind.deliveryNote
        ? 'Date de livraison'
        : 'Date souhaitée';

    return Scaffold(
      appBar: AppBar(
        title: Text(
            isEditing ? 'Modifier le $label' : 'Nouveau ${label.toLowerCase()}'),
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

                  Text('Client *',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _ClientSelector(
                    clients: clientsState.clients,
                    selectedClientId: formState.clientId,
                    onChanged: formNotifier.setClientId,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _DateField(
                          label: "Date d'émission",
                          date: formState.issueDate,
                          onChanged: formNotifier.setIssueDate,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _DateField(
                          label: dueLabel,
                          date: formState.dueDate,
                          onChanged: formNotifier.setDueDate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  LineItemsEditor(
                    items: formState.lineItems,
                    onItemsChanged: formNotifier.updateLineItems,
                    catalogItems: catalogAsync.valueOrNull ?? [],
                    onPickCatalog: (index) async {
                      final items = catalogAsync.valueOrNull ?? [];
                      if (items.isEmpty) return;
                      final selected =
                          await showCatalogPickerDialog(context, items: items);
                      if (selected != null) {
                        formNotifier.applyCatalogItem(index, selected);
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  Text('Remise globale',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _discountPercentController,
                          decoration: const InputDecoration(
                            labelText: 'Remise en %',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          onChanged: (v) => formNotifier.setGlobalDiscountPercent(
                              double.tryParse(v.replaceAll(',', '.')) ?? 0),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _discountAmountController,
                          decoration: const InputDecoration(
                            labelText: 'Remise en FCFA',
                            suffixText: 'FCFA',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          onChanged: (v) => formNotifier.setGlobalDiscountAmount(
                              double.tryParse(v.replaceAll(',', '.')) ?? 0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _TotalsCard(
                    subtotal: formState.totals.subtotal,
                    totalTax: formState.totals.totalTax,
                    totalDiscount: formState.totals.totalDiscount,
                    globalDiscount: formState.totals.globalDiscountAmount,
                    grandTotal: formState.totals.grandTotal,
                  ),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Notes pour le client...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    onChanged: (v) =>
                        formNotifier.setNotes(v.isEmpty ? null : v),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _termsController,
                    decoration: const InputDecoration(
                      labelText: 'Conditions',
                      hintText: 'Modalités, mentions...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    onChanged: (v) =>
                        formNotifier.setTerms(v.isEmpty ? null : v),
                  ),
                  const SizedBox(height: 32),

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
                          icon: const Icon(Icons.check),
                          label: const Text('Valider'),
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

  Future<void> _save(DocumentFormNotifier notifier,
      {required bool asDraft}) async {
    if (!_formKey.currentState!.validate()) return;
    final id = await notifier.save(asDraft: asDraft);
    if (id != null && mounted) {
      ref.read(documentsListProvider(widget.kind).notifier).load();
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${DocumentKind.label(widget.kind)} enregistré.')),
      );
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
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => _ClientPickerDialog(
          clients: clients,
          selectedId: selectedClientId,
          onSelected: (id) {
            onChanged(id);
            Navigator.of(ctx).pop();
          },
        ),
      ),
      child: InputDecorator(
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
          suffixIcon: Icon(Icons.arrow_drop_down),
        ),
        child: selectedClientId != null
            ? _selected(theme)
            : Text('Sélectionner un client',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ),
    );
  }

  Widget _selected(ThemeData theme) {
    final client = clients.cast<Client?>().firstWhere(
          (c) => c?.id == selectedClientId,
          orElse: () => null,
        );
    if (client == null) {
      return Text('Client introuvable',
          style: TextStyle(color: theme.colorScheme.error));
    }
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
            style: TextStyle(
                fontSize: 12, color: theme.colorScheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(client.name,
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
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
    return widget.clients
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            (c.email?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return AlertDialog(
      title: const Text('Sélectionner un client'),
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
                  ? const Center(child: Text('Aucun client trouvé'))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final c = filtered[i];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(c.name.isNotEmpty
                                ? c.name[0].toUpperCase()
                                : '?'),
                          ),
                          title: Text(c.name),
                          subtitle: c.email != null ? Text(c.email!) : null,
                          selected: c.id == widget.selectedId,
                          onTap: () => widget.onSelected(c.id),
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
          lastDate: DateTime(2035),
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
            _row(theme, 'Sous-total HT', subtotal.formatCurrency()),
            if (totalDiscount > 0)
              _row(theme, 'Remises lignes',
                  '-${totalDiscount.formatCurrency()}',
                  color: theme.colorScheme.error),
            if (globalDiscount > 0)
              _row(theme, 'Remise globale',
                  '-${globalDiscount.formatCurrency()}',
                  color: theme.colorScheme.error),
            _row(theme, 'Total taxes', totalTax.formatCurrency()),
            const Divider(height: 16),
            _row(theme, 'Total TTC', grandTotal.formatCurrency(),
                bold: true, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value,
      {bool bold = false, Color? color}) {
    final style = bold
        ? theme.textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: color)
        : theme.textTheme.bodyMedium?.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
