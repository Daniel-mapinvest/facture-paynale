import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/shared/models/client.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';

class ClientDetailsScreen extends ConsumerStatefulWidget {
  final String clientId;

  const ClientDetailsScreen({super.key, required this.clientId});

  @override
  ConsumerState<ClientDetailsScreen> createState() =>
      _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends ConsumerState<ClientDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _onEdit() {
    context.push(
      AppRoutes.clientEdit.replaceFirst(':id', widget.clientId),
    );
  }

  Future<void> _onToggleActive(Client client) async {
    final newStatus = !client.isActive;
    await ref
        .read(clientsProvider.notifier)
        .toggleActive(client.id, newStatus);
  }

  Future<void> _onDelete(Client client) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le client'),
        content: Text(
          'Voulez-vous vraiment supprimer "${client.name}" ?\n'
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success =
          await ref.read(clientsProvider.notifier).deleteClient(client.id);
      if (success && mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientAsync = ref.watch(clientDetailProvider(widget.clientId));

    return clientAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              const Text('Impossible de charger le client.'),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.invalidate(clientDetailProvider(widget.clientId)),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (client) => _buildContent(context, client),
    );
  }

  Widget _buildContent(BuildContext context, Client client) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnterprise = client.clientType == 'business';

    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
        actions: [
          if (client.phone != null)
            IconButton(
              icon: const Icon(Icons.phone_outlined),
              tooltip: 'Appeler',
              onPressed: () => _launchPhone(client.phone!),
            ),
          if (client.email != null)
            IconButton(
              icon: const Icon(Icons.email_outlined),
              tooltip: 'Envoyer un e-mail',
              onPressed: () => _launchEmail(client.email!),
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  _onEdit();
                case 'toggle':
                  _onToggleActive(client);
                case 'delete':
                  _onDelete(client);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Modifier'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'toggle',
                child: ListTile(
                  leading: Icon(
                    client.isActive
                        ? Icons.block_outlined
                        : Icons.check_circle_outlined,
                  ),
                  title: Text(
                    client.isActive ? 'Désactiver' : 'Activer',
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outlined, color: colorScheme.error),
                  title: Text(
                    'Supprimer',
                    style: TextStyle(color: colorScheme.error),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Client info card ──────────────────────────────────────
          _ClientInfoCard(client: client),

          // ── Tabs ──────────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Infos'),
              Tab(text: 'Factures'),
              Tab(text: 'Devis'),
            ],
          ),

          // ── Tab content ───────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _InfoTab(client: client),
                _InvoicesTab(clientId: widget.clientId),
                _QuotesTab(clientId: widget.clientId),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onEdit,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Modifier'),
      ),
    );
  }
}

// ── Client Info Card ───────────────────────────────────────────────────────

class _ClientInfoCard extends StatelessWidget {
  final Client client;

  const _ClientInfoCard({required this.client});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnterprise = client.clientType == 'business';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isEnterprise
              ? [
                  colorScheme.tertiaryContainer,
                  colorScheme.tertiaryContainer.withOpacity(0.6),
                ]
              : [
                  colorScheme.primaryContainer,
                  colorScheme.primaryContainer.withOpacity(0.6),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: isEnterprise
                ? colorScheme.tertiary
                : colorScheme.primary,
            child: Text(
              _initials(client.name),
              style: theme.textTheme.titleLarge?.copyWith(
                color: isEnterprise
                    ? colorScheme.onTertiary
                    : colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isEnterprise
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: (isEnterprise
                                ? colorScheme.tertiary
                                : colorScheme.primary)
                            .withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isEnterprise ? 'Entreprise' : 'Particulier',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isEnterprise
                              ? colorScheme.onTertiaryContainer
                              : colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!client.isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Inactif',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                  ],
                ),
                if (client.contactName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Contact: ${client.contactName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: (isEnterprise
                              ? colorScheme.onTertiaryContainer
                              : colorScheme.onPrimaryContainer)
                          .withOpacity(0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}

// ── Info Tab ───────────────────────────────────────────────────────────────

class _InfoTab extends StatelessWidget {
  final Client client;

  const _InfoTab({required this.client});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Coordonnées
        _DetailSection(
          title: 'Coordonnées',
          icon: Icons.contact_phone_outlined,
          children: [
            if (client.email != null)
              _DetailTile(
                icon: Icons.email_outlined,
                label: 'E-mail',
                value: client.email!,
              ),
            if (client.phone != null)
              _DetailTile(
                icon: Icons.phone_outlined,
                label: 'Téléphone',
                value: client.phone!,
              ),
          ],
        ),

        // Adresse
        if (client.address != null ||
            client.city != null ||
            client.country != null)
          _DetailSection(
            title: 'Adresse',
            icon: Icons.location_on_outlined,
            children: [
              if (client.address != null)
                _DetailTile(
                  icon: Icons.home_outlined,
                  label: 'Adresse',
                  value: client.address!,
                ),
              if (client.city != null)
                _DetailTile(
                  icon: Icons.location_city_outlined,
                  label: 'Ville',
                  value: client.city!,
                ),
              if (client.country != null)
                _DetailTile(
                  icon: Icons.flag_outlined,
                  label: 'Pays',
                  value: client.country!,
                ),
            ],
          ),

        // Fiscal
        if (client.taxId != null)
          _DetailSection(
            title: 'Informations fiscales',
            icon: Icons.receipt_long_outlined,
            children: [
              _DetailTile(
                icon: Icons.numbers_outlined,
                label: 'N° fiscal / SIRET',
                value: client.taxId!,
              ),
            ],
          ),

        // Notes
        if (client.notes != null && client.notes!.isNotEmpty)
          _DetailSection(
            title: 'Notes',
            icon: Icons.notes_outlined,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  client.notes!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),

        // Metadata
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Créé le ${dateFormat.format(client.createdAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Modifié le ${dateFormat.format(client.updatedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Invoices Tab ───────────────────────────────────────────────────────────

class _InvoicesTab extends ConsumerWidget {
  final String clientId;

  const _InvoicesTab({required this.clientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final invoicesAsync = ref.watch(clientInvoicesProvider(clientId));

    return invoicesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: colorScheme.error),
            const SizedBox(height: 8),
            const Text('Erreur de chargement des factures.'),
            TextButton(
              onPressed: () =>
                  ref.invalidate(clientInvoicesProvider(clientId)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
      data: (invoices) {
        if (invoices.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_outlined,
                  size: 56,
                  color: colorScheme.onSurfaceVariant.withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                Text(
                  'Aucune facture',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Les factures de ce client apparaîtront ici.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        // Calculate outstanding amount
        double totalOutstanding = 0;
        for (final inv in invoices) {
          final status = inv['status'] as String? ?? '';
          if (status != 'paid' && status != 'cancelled') {
            totalOutstanding +=
                (inv['total_amount'] as num?)?.toDouble() ?? 0;
          }
        }

        return Column(
          children: [
            // Outstanding amount card
            if (totalOutstanding > 0)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: colorScheme.error,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Montant impayé',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                          Text(
                            totalOutstanding.formatCurrency(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Invoice list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: invoices.length,
                itemBuilder: (context, index) {
                  final inv = invoices[index];
                  return _DocumentTile(
                    number: inv['invoice_number'] as String? ?? '-',
                    date: inv['issue_date'] as String? ??
                        inv['created_at'] as String? ??
                        '',
                    amount: (inv['total_amount'] as num?)?.toDouble() ?? 0,
                    status: inv['status'] as String? ?? 'draft',
                    onTap: () {
                      final id = inv['id'] as String;
                      context.push(
                        AppRoutes.invoiceDetails.replaceFirst(':id', id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Quotes Tab ─────────────────────────────────────────────────────────────

class _QuotesTab extends ConsumerWidget {
  final String clientId;

  const _QuotesTab({required this.clientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final quotesAsync = ref.watch(clientQuotesProvider(clientId));

    return quotesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: colorScheme.error),
            const SizedBox(height: 8),
            const Text('Erreur de chargement des devis.'),
            TextButton(
              onPressed: () =>
                  ref.invalidate(clientQuotesProvider(clientId)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
      data: (quotes) {
        if (quotes.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 56,
                  color: colorScheme.onSurfaceVariant.withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                Text(
                  'Aucun devis',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Les devis de ce client apparaîtront ici.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: quotes.length,
          itemBuilder: (context, index) {
            final q = quotes[index];
            return _DocumentTile(
              number: q['quote_number'] as String? ?? '-',
              date: q['issue_date'] as String? ??
                  q['created_at'] as String? ??
                  '',
              amount: (q['total_amount'] as num?)?.toDouble() ?? 0,
              status: q['status'] as String? ?? 'draft',
              onTap: () {
                final id = q['id'] as String;
                context.push(
                  AppRoutes.quoteDetails.replaceFirst(':id', id),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ── Document Tile ──────────────────────────────────────────────────────────

class _DocumentTile extends StatelessWidget {
  final String number;
  final String date;
  final double amount;
  final String status;
  final VoidCallback onTap;

  const _DocumentTile({
    required this.number,
    required this.date,
    required this.amount,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String formattedDate = date;
    try {
      final parsed = DateTime.parse(date);
      formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {}

    final statusInfo = _statusInfo(status, colorScheme);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Row(
          children: [
            Text(
              number,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusInfo.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                statusInfo.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: statusInfo.color,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          formattedDate,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Text(
          amount.formatCurrency(),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  _StatusInfo _statusInfo(String status, ColorScheme cs) {
    switch (status) {
      case 'paid':
        return _StatusInfo('Payée', cs.primary);
      case 'sent':
        return _StatusInfo('Envoyée', cs.tertiary);
      case 'overdue':
        return _StatusInfo('En retard', cs.error);
      case 'cancelled':
        return _StatusInfo('Annulée', cs.outline);
      case 'accepted':
        return _StatusInfo('Accepté', cs.primary);
      case 'rejected':
        return _StatusInfo('Refusé', cs.error);
      case 'expired':
        return _StatusInfo('Expiré', cs.outline);
      case 'draft':
      default:
        return _StatusInfo('Brouillon', cs.onSurfaceVariant);
    }
  }
}

class _StatusInfo {
  final String label;
  final Color color;

  const _StatusInfo(this.label, this.color);
}

// ── Detail Section ─────────────────────────────────────────────────────────

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Icon(icon, color: colorScheme.onSurfaceVariant),
      title: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyLarge,
      ),
      dense: true,
    );
  }
}
