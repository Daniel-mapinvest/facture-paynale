import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/shared/models/client.dart';

class ClientsListScreen extends ConsumerStatefulWidget {
  const ClientsListScreen({super.key});

  @override
  ConsumerState<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends ConsumerState<ClientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await ref.read(clientsProvider.notifier).loadClients();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final clientsState = ref.watch(clientsProvider);
    final filteredClients = clientsState.filteredClients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // ── Search bar ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Rechercher un client...',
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
                      ref.read(clientsProvider.notifier).setSearchQuery('');
                    },
                  ),
              ],
              onChanged: (value) {
                ref.read(clientsProvider.notifier).setSearchQuery(value);
                setState(() {}); // update clear button visibility
              },
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(
                colorScheme.surfaceContainerHighest.withOpacity(0.5),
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
                  selected: clientsState.filterActive == null,
                  onSelected: (_) {
                    ref.read(clientsProvider.notifier).setFilterActive(null);
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Actifs',
                  selected: clientsState.filterActive == true,
                  onSelected: (_) {
                    ref.read(clientsProvider.notifier).setFilterActive(true);
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Inactifs',
                  selected: clientsState.filterActive == false,
                  onSelected: (_) {
                    ref.read(clientsProvider.notifier).setFilterActive(false);
                  },
                ),
                const Spacer(),
                Text(
                  '${filteredClients.length} client${filteredClients.length > 1 ? 's' : ''}',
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
              clientsState,
              filteredClients,
              theme,
              colorScheme,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.clientNew),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Nouveau client'),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ClientsState clientsState,
    List<Client> filteredClients,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    // Loading state
    if (clientsState.isLoading && clientsState.clients.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (clientsState.error != null && clientsState.clients.isEmpty) {
      return _ErrorView(
        message: clientsState.error!,
        onRetry: _onRefresh,
      );
    }

    // Empty state
    if (filteredClients.isEmpty) {
      if (clientsState.searchQuery.isNotEmpty ||
          clientsState.filterActive != null) {
        return _EmptySearchView(
          query: clientsState.searchQuery,
        );
      }
      return _EmptyClientsView(
        onAdd: () => context.push(AppRoutes.clientNew),
      );
    }

    // Client list
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: filteredClients.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final client = filteredClients[index];
          return _ClientCard(
            client: client,
            onTap: () {
              context.push(
                AppRoutes.clientDetails.replaceFirst(':id', client.id),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Client Card ────────────────────────────────────────────────────────────

class _ClientCard extends StatelessWidget {
  final Client client;
  final VoidCallback onTap;

  const _ClientCard({required this.client, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnterprise = client.clientType == 'business';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: isEnterprise
                    ? colorScheme.tertiaryContainer
                    : colorScheme.primaryContainer,
                child: Text(
                  _initials(client.name),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isEnterprise
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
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
                            client.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TypeBadge(
                          label: isEnterprise ? 'Entreprise' : 'Particulier',
                          isEnterprise: isEnterprise,
                        ),
                        if (!client.isActive) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Inactif',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Contact details
                    _ContactRow(
                      items: [
                        if (client.phone != null)
                          _ContactItem(
                            icon: Icons.phone_outlined,
                            text: client.phone!,
                          ),
                        if (client.email != null)
                          _ContactItem(
                            icon: Icons.email_outlined,
                            text: client.email!,
                          ),
                        if (client.city != null)
                          _ContactItem(
                            icon: Icons.location_on_outlined,
                            text: client.city!,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Chevron
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
            ],
          ),
        ),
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

// ── Contact Row ────────────────────────────────────────────────────────────

class _ContactItem {
  final IconData icon;
  final String text;

  const _ContactItem({required this.icon, required this.text});
}

class _ContactRow extends StatelessWidget {
  final List<_ContactItem> items;

  const _ContactRow({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: items.map((item) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 14,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                item.text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

// ── Type Badge ─────────────────────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  final String label;
  final bool isEnterprise;

  const _TypeBadge({required this.label, required this.isEnterprise});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isEnterprise
            ? colorScheme.tertiaryContainer.withOpacity(0.6)
            : colorScheme.primaryContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isEnterprise
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onPrimaryContainer,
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

class _EmptyClientsView extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyClientsView({required this.onAdd});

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
              Icons.people_outline_rounded,
              size: 80,
              color: colorScheme.onSurfaceVariant.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun client',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Commencez par ajouter votre premier client\npour créer des factures et devis.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Ajouter un client'),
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
              color: colorScheme.onSurfaceVariant.withOpacity(0.4),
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
                  ? 'Aucun client ne correspond à "$query".'
                  : 'Aucun client ne correspond aux filtres sélectionnés.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withOpacity(0.7),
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
