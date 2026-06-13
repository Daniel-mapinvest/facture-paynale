import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:facturier_pro/core/utils/calculation_utils.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';

// ── Editable line item model ────────────────────────────────────────────────

/// Mutable line item used while editing a quote or invoice form.
class EditableLineItem {
  String? catalogItemId;
  String description;
  double quantity;
  String? unit;
  double unitPrice;
  double taxRate;
  double discountPercent;

  // Controllers kept alive for the form
  final TextEditingController descriptionController;
  final TextEditingController quantityController;
  final TextEditingController unitPriceController;
  final TextEditingController taxRateController;
  final TextEditingController discountController;

  EditableLineItem({
    this.catalogItemId,
    this.description = '',
    this.quantity = 1,
    this.unit,
    this.unitPrice = 0,
    this.taxRate = 19.25,
    this.discountPercent = 0,
  })  : descriptionController = TextEditingController(text: description),
        quantityController =
            TextEditingController(text: quantity == quantity.roundToDouble() ? quantity.toInt().toString() : quantity.toString()),
        unitPriceController =
            TextEditingController(text: unitPrice == 0 ? '' : unitPrice.toString()),
        taxRateController = TextEditingController(text: taxRate.toString()),
        discountController = TextEditingController(
            text: discountPercent == 0 ? '' : discountPercent.toString());

  /// Calculated totals for this line.
  LineTotals get totals => CalculationUtils.calculateLineTotal(
        quantity: quantity,
        unitPrice: unitPrice,
        taxRate: taxRate,
        discountPercent: discountPercent,
      );

  void dispose() {
    descriptionController.dispose();
    quantityController.dispose();
    unitPriceController.dispose();
    taxRateController.dispose();
    discountController.dispose();
  }
}

// ── Line items editor widget ────────────────────────────────────────────────

/// Reusable editor for a list of document line items.
///
/// Used by both quote and invoice forms.
class LineItemsEditor extends StatelessWidget {
  const LineItemsEditor({
    super.key,
    required this.items,
    required this.onItemsChanged,
    required this.catalogItems,
    this.onPickCatalog,
  });

  final List<EditableLineItem> items;
  final ValueChanged<List<EditableLineItem>> onItemsChanged;
  final List<CatalogItem> catalogItems;
  final void Function(int index)? onPickCatalog;

  void _addItem() {
    items.add(EditableLineItem());
    onItemsChanged(items);
  }

  void _removeItem(int index) {
    items[index].dispose();
    items.removeAt(index);
    onItemsChanged(items);
  }

  void _notifyChanged() {
    onItemsChanged(items);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.list_alt, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Lignes du document',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.playlist_add,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucune ligne ajoutee',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter une ligne'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...List.generate(items.length, (index) {
            return _LineItemCard(
              key: ValueKey('line_$index'),
              index: index,
              item: items[index],
              catalogItems: catalogItems,
              onChanged: _notifyChanged,
              onRemove: () => _removeItem(index),
              onPickCatalog: onPickCatalog != null
                  ? () => onPickCatalog!(index)
                  : null,
            );
          }),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une ligne'),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Single line item card ───────────────────────────────────────────────────

class _LineItemCard extends StatelessWidget {
  const _LineItemCard({
    super.key,
    required this.index,
    required this.item,
    required this.catalogItems,
    required this.onChanged,
    required this.onRemove,
    this.onPickCatalog,
  });

  final int index;
  final EditableLineItem item;
  final List<CatalogItem> catalogItems;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final VoidCallback? onPickCatalog;

  double _parseDouble(String value) {
    return double.tryParse(value.replaceAll(',', '.').replaceAll(' ', '')) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = item.totals;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with index and delete
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Ligne ${index + 1}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (onPickCatalog != null)
                  IconButton(
                    onPressed: onPickCatalog,
                    icon: const Icon(Icons.inventory_2_outlined),
                    tooltip: 'Choisir du catalogue',
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                  ),
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline,
                      color: theme.colorScheme.error),
                  tooltip: 'Supprimer la ligne',
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            TextFormField(
              controller: item.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'Saisissez la description du produit ou service',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              maxLines: 2,
              minLines: 1,
              onChanged: (v) {
                item.description = v;
                onChanged();
              },
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'La description est requise';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Quantity and Unit Price row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: item.quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantite *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]')),
                    ],
                    onChanged: (v) {
                      item.quantity = _parseDouble(v);
                      onChanged();
                    },
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Requis';
                      }
                      final parsed = _parseDouble(v);
                      if (parsed <= 0) return '> 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: item.unitPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Prix unitaire *',
                      suffixText: 'FCFA',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]')),
                    ],
                    onChanged: (v) {
                      item.unitPrice = _parseDouble(v);
                      onChanged();
                    },
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Requis';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tax rate and Discount row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: item.taxRateController,
                    decoration: const InputDecoration(
                      labelText: 'Taxe (%)',
                      suffixText: '%',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]')),
                    ],
                    onChanged: (v) {
                      item.taxRate = _parseDouble(v);
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: item.discountController,
                    decoration: const InputDecoration(
                      labelText: 'Remise (%)',
                      suffixText: '%',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]')),
                    ],
                    onChanged: (v) {
                      item.discountPercent = _parseDouble(v);
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Line total display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HT : ${totals.amountBeforeTax.formatCurrency()}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (totals.taxAmount > 0)
                        Text(
                          'Taxe : ${totals.taxAmount.formatCurrency()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      if (totals.discountAmount > 0)
                        Text(
                          'Remise : -${totals.discountAmount.formatCurrency()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total TTC',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        totals.totalAmount.formatCurrency(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Catalog picker dialog ───────────────────────────────────────────────────

/// Shows a dialog to pick an item from the catalog.
/// Returns the selected [CatalogItem] or null if cancelled.
Future<CatalogItem?> showCatalogPickerDialog(
  BuildContext context, {
  required List<CatalogItem> items,
}) async {
  return showDialog<CatalogItem>(
    context: context,
    builder: (ctx) => _CatalogPickerDialog(items: items),
  );
}

class _CatalogPickerDialog extends StatefulWidget {
  const _CatalogPickerDialog({required this.items});

  final List<CatalogItem> items;

  @override
  State<_CatalogPickerDialog> createState() => _CatalogPickerDialogState();
}

class _CatalogPickerDialogState extends State<_CatalogPickerDialog> {
  String _query = '';

  List<CatalogItem> get _filtered {
    if (_query.isEmpty) return widget.items;
    final q = _query.toLowerCase();
    return widget.items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          (item.description?.toLowerCase().contains(q) ?? false) ||
          (item.sku?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;

    return AlertDialog(
      title: const Text('Choisir du catalogue'),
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
                        'Aucun article trouve',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, index) {
                        final item = filtered[index];
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            child: Icon(
                              item.itemType == 'service'
                                  ? Icons.build_outlined
                                  : Icons.inventory_2_outlined,
                              size: 18,
                              color:
                                  theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${item.unitPrice.formatCurrency()} - Taxe ${(item.defaultTaxRate ?? 0).formatPercent()}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: item.sku != null
                              ? Chip(
                                  label: Text(
                                    item.sku!,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                )
                              : null,
                          onTap: () => Navigator.of(ctx).pop(item),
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
