import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/features/quotes/presentation/providers/quotes_provider.dart';
import 'package:facturier_pro/shared/models/quote.dart';

class QuotesListScreen extends ConsumerStatefulWidget {
  const QuotesListScreen({super.key});

  @override
  ConsumerState<QuotesListScreen> createState() => _QuotesListScreenState();
}

class _QuotesListScreenState extends ConsumerState<QuotesListScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quotesState = ref.watch(quotesListProvider);
    final notifier = ref.read(quotesListProvider.notifier);
    final quotes = quotesState.filteredQuotes;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un devis...',
                  border: InputBorder.none,
                ),
                onChanged: notifier.setSearchQuery,
              )
            : const Text('Devis'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            tooltip: _showSearch ? 'Fermer' : 'Rechercher',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  notifier.setSearchQuery('');
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _StatusChip(
                  label: 'Tous',
                  selected: quotesState.statusFilter == null,
                  onSelected: (_) => notifier.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Brouillon',
                  selected: quotesState.statusFilter == 'draft',
                  onSelected: (_) => notifier.setStatusFilter('draft'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Envoye',
                  selected: quotesState.statusFilter == 'sent',
                  onSelected: (_) => notifier.setStatusFilter('sent'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Accepte',
                  selected: quotesState.statusFilter == 'accepted',
                  onSelected: (_) => notifier.setStatusFilter('accepted'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Refuse',
                  selected: quotesState.statusFilter == 'rejected',
                  onSelected: (_) => notifier.setStatusFilter('rejected'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Expire',
                  selected: quotesState.statusFilter == 'expired',
                  onSelected: (_) => notifier.setStatusFilter('expired'),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: quotesState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : quotesState.error != null
                    ? _ErrorView(
                        message: quotesState.error!,
                        onRetry: notifier.loadQuotes,
                      )
                    : quotes.isEmpty
                        ? _EmptyView(
                            hasFilter: quotesState.statusFilter != null ||
                                quotesState.searchQuery.isNotEmpty,
                          )
                        : RefreshIndicator(
                            onRefresh: notifier.loadQuotes,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: quotes.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final quote = quotes[index];
                                return _QuoteCard(
                                  quote: quote,
                                  onTap: () => context.push(
                                    '/quotes/${quote.id}',
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.quoteNew),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau devis'),
      ),
    );
  }
}

// ── Status filter chip ──────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
    );
  }
}

// ── Quote card ──────────────────────────────────────────────────────────────

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote, required this.onTap});

  final Quote quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quote.quoteNumber,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _QuoteStatusChip(status: quote.status),
                ],
              ),
              const SizedBox(height: 8),
              if (quote.client != null)
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        quote.client!.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    quote.issueDate.formatShort,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    quote.totalAmount.formatCurrency(),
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
      ),
    );
  }
}

// ── Status chip ─────────────────────────────────────────────────────────────

class _QuoteStatusChip extends StatelessWidget {
  const _QuoteStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  static (String, Color) _statusInfo(String status) {
    return switch (status) {
      'draft' => ('Brouillon', Colors.grey),
      'sent' => ('Envoye', Colors.blue),
      'accepted' => ('Accepte', Colors.green),
      'rejected' => ('Refuse', Colors.red),
      'expired' => ('Expire', Colors.orange),
      'converted' => ('Converti', Colors.teal),
      _ => (status, Colors.grey),
    };
  }
}

// ── Empty view ──────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView({this.hasFilter = false});

  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter ? Icons.filter_list_off : Icons.description_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter
                  ? 'Aucun devis ne correspond a vos criteres'
                  : 'Aucun devis pour le moment',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (!hasFilter) ...[
              const SizedBox(height: 8),
              Text(
                'Creez votre premier devis en appuyant sur le bouton ci-dessous.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Error view ──────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
