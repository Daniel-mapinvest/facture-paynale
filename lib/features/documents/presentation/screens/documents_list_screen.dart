import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/documents/presentation/providers/documents_provider.dart';
import 'package:facturier_pro/shared/models/business_document.dart';

class DocumentsListScreen extends ConsumerWidget {
  const DocumentsListScreen({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(documentsListProvider(kind));
    final notifier = ref.read(documentsListProvider(kind).notifier);
    final theme = Theme.of(context);
    final path = DocumentKind.path(kind);

    return Scaffold(
      appBar: AppBar(title: Text(DocumentKind.labelPlural(kind))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/$path/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: notifier.setSearchQuery,
            ),
          ),
          Expanded(
            child: state.isLoading && state.documents.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.error != null && state.documents.isEmpty
                    ? _ErrorView(message: state.error!, onRetry: notifier.load)
                    : state.filtered.isEmpty
                        ? _EmptyView(kind: kind)
                        : RefreshIndicator(
                            onRefresh: notifier.load,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                              itemCount: state.filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (ctx, i) {
                                final doc = state.filtered[i];
                                return _DocumentCard(
                                  doc: doc,
                                  onTap: () =>
                                      context.push('/$path/${doc.id}'),
                                  theme: theme,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard(
      {required this.doc, required this.onTap, required this.theme});

  final BusinessDocument doc;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusChip(doc.status);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(doc.documentNumber,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${doc.client?.name ?? 'Client'} · ${doc.issueDate.formatShort}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(doc.totalAmount.formatCurrency(),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(label,
                  style: theme.textTheme.labelSmall?.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }

  (String, Color) _statusChip(String status) => switch (status) {
        'draft' => ('Brouillon', Colors.grey),
        'sent' => ('Validé', Colors.blue),
        'completed' => ('Terminé', Colors.green),
        'cancelled' => ('Annulé', Colors.red),
        _ => (status, Colors.grey),
      };
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.kind});
  final String kind;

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
              kind == DocumentKind.deliveryNote
                  ? Icons.local_shipping_outlined
                  : Icons.shopping_cart_outlined,
              size: 72,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text('Aucun ${DocumentKind.label(kind).toLowerCase()}',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Touchez « Nouveau » pour créer votre premier document.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    );
  }
}
