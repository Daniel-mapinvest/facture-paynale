import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';

class CatalogListScreen extends ConsumerStatefulWidget {
  const CatalogListScreen({super.key});

  @override
  ConsumerState<CatalogListScreen> createState() => _CatalogListScreenState();
}

class _CatalogListScreenState extends ConsumerState<CatalogListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await ref.read(catalogProvider.notifier).loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catalogState = ref.watch(catalogProvider);
    final filteredItems = catalogState.filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // ── Search bar ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Rechercher un article...',
              leading: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.search),
              ),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      ref.read(catalogProvider.notifier).setSearchQuery('');
                    },
                  ),
              ],
              onChanged: (value) {
                ref.read(catalogProvider.notifier).setSearchQuery(value);
                setState(() {});
              },
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(
                colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
          ),

          // ── Filter chips ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Tous',
                  selected: catalogState.filterType == null,
                  onSelected: (_) {
                    ref.read(catalogProvider.notifier).setFilterType(null);
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Produits',
                  selected: catalogState.filterType == 'product',
                  onSelected: (_) {
                    ref
                        .read(catalogProvider.notifier)
                        .setFilterType('product');
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Services',
                  selected: catalogState.filterType == 'service',
                  onSelected: (_) {
                    ref
                        .read(catalogProvider.notifier)
                        .setFilterType('service');
                  },
                ),
                const Spacer(),
                Text(
                  '${filteredItems.length} article${filteredItems.length > 1 ? 's' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // ── Content ───────────────────────────────────────────────
          Expanded(
            child: _buildContent(
              context,
              catalogState,
              filteredItems,
              theme,
              colorScheme,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.catalogNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvel article'),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    CatalogState catalogState,
    List<CatalogItem> filteredItems,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    // Loading state
    if (catalogState.isLoading && catalogState.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (catalogState.error != null && catalogState.items.isEmpty) {
      return _ErrorView(
        message: catalogState.error!,
        onRetry: _onRefresh,
      );
    }

    // Empty state
    if (filteredItems.isEmpty) {
      if (catalogState.searchQuery.isNotEmpty ||
          catalogState.filterType != null) {
        return _EmptySearchView(query: catalogState.searchQuery);
      }
      return _EmptyCatalogView(
        onAdd: () => context.push(AppRoutes.catalogNew),
      );
    }

    // Item list
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: filteredItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return _CatalogItemCard(
            item: item,
            onTap: () {
              context.push(
                AppRoutes.catalogEdit.replaceFirst(':id', item.id),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Catalog Item Card ──────────────────────────────────────────────────────

class _CatalogItemCard extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onTap;

  const _CatalogItemCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isProduct = item.itemType == 'product';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isProduct
                      ? colorScheme.secondaryContainer
                      : colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isProduct
                      ? Icons.inventory_2_outlined
                      : Icons.miscellaneous_services_outlined,
                  color: isProduct
                      ? colorScheme.onSecondaryContainer
                      : colorScheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + badge
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TypeBadge(
                          label: isProduct ? 'Produit' : 'Service',
                          isProduct: isProduct,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Description
                    if (item.description != null &&
                        item.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          item.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    // Unit and reference
                    Row(
                      children: [
                        if (item.unit != null) ...[
                          Icon(
                            Icons.straighten_outlined,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _unitLabel(item.unit!),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (item.sku != null &&
                            item.sku!.isNotEmpty) ...[
                          Icon(
                            Icons.qr_code_outlined,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.sku!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.unitPrice.formatCurrency(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (item.defaultTaxRate != null && item.defaultTaxRate! > 0)
                    Text(
                      'Taxe ${item.defaultTaxRate!.formatPercent()}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _unitLabel(String unit) {
    const labels = {
      'unit': 'Unité',
      'piece': 'Pièce',
      'hour': 'Heure',
      'day': 'Jour',
      'kg': 'kg',
      'm': 'm',
      'm2': 'm²',
      'lot': 'Forfait',
    };
    return labels[unit] ?? unit;
  }
}

// ── Type Badge ─────────────────────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  final String label;
  final bool isProduct;

  const _TypeBadge({required this.label, required this.isProduct});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isProduct
            ? colorScheme.secondaryContainer.withValues(alpha: 0.6)
            : colorScheme.tertiaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isProduct
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onTertiaryContainer,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}

// ── Filter Chip ────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

// ── Empty States ───────────────────────────────────────────────────────────

class _EmptyCatalogView extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyCatalogView({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_outlined,
              size: 80,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Catalogue vide',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoutez vos produits et services\npour les utiliser dans vos factures et devis.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter un article'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchView extends StatelessWidget {
  final String query;

  const _EmptySearchView({required this.query});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun résultat',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              query.isNotEmpty
                  ? 'Aucun article ne correspond à "$query".'
                  : 'Aucun article ne correspond aux filtres sélectionnés.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error View ─────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
