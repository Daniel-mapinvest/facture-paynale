import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/app_router.dart';
import '../../theme/app_colors.dart';

/// Responsive application shell with adaptive navigation.
///
/// - Mobile (< 768px): [BottomNavigationBar] + FAB for quick create.
/// - Tablet / Desktop (>= 768px): [NavigationRail] sidebar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  // ── Navigation destinations ──────────────────────────────────────────────

  static const _destinations = <_NavDestination>[
    _NavDestination(
      label: 'Accueil',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      path: AppRoutes.dashboard,
    ),
    _NavDestination(
      label: 'Clients',
      icon: Icons.people_outlined,
      selectedIcon: Icons.people,
      path: AppRoutes.clients,
    ),
    _NavDestination(
      label: 'Catalogue',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      path: AppRoutes.catalog,
    ),
    _NavDestination(
      label: 'Devis',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      path: AppRoutes.quotes,
    ),
    _NavDestination(
      label: 'Factures',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      path: AppRoutes.invoices,
    ),
    _NavDestination(
      label: 'Paramètres',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      path: AppRoutes.settings,
    ),
  ];

  // ── Helpers ──────────────────────────────────────────────────────────────

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _destinations.length; i++) {
      if (location == _destinations[i].path) return i;
    }
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    final dest = _destinations[index];
    context.go(dest.path);
  }

  // ── Quick create bottom sheet ────────────────────────────────────────────

  void _showQuickCreateSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Création rapide',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _QuickCreateTile(
                  icon: Icons.person_add_outlined,
                  label: 'Nouveau client',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.clientNew);
                  },
                ),
                _QuickCreateTile(
                  icon: Icons.description_outlined,
                  label: 'Nouveau devis',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.quoteNew);
                  },
                ),
                _QuickCreateTile(
                  icon: Icons.receipt_long_outlined,
                  label: 'Nouvelle facture',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.invoiceNew);
                  },
                ),
                _QuickCreateTile(
                  icon: Icons.local_shipping_outlined,
                  label: 'Nouveau bon de livraison',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('${AppRoutes.deliveryNotes}/new');
                  },
                ),
                _QuickCreateTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Nouveau bon de commande',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('${AppRoutes.purchaseOrders}/new');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 768;
    final selected = _selectedIndex(context);

    if (isWide) {
      return _WideLayout(
        selectedIndex: selected,
        destinations: _destinations,
        onDestinationSelected: (i) => _onDestinationSelected(context, i),
        child: child,
      );
    }

    return _NarrowLayout(
      selectedIndex: selected,
      destinations: _destinations,
      onDestinationSelected: (i) => _onDestinationSelected(context, i),
      onFabPressed: () => _showQuickCreateSheet(context),
      child: child,
    );
  }
}

// ── Wide layout (NavigationRail) ───────────────────────────────────────────

class _WideLayout extends StatelessWidget {
  const _WideLayout({
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
    required this.child,
  });

  final int selectedIndex;
  final List<_NavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpanded = MediaQuery.sizeOf(context).width >= 1200;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: isExpanded,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            backgroundColor: theme.colorScheme.surface,
            indicatorColor: theme.colorScheme.primaryContainer,
            labelType: isExpanded
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.selected,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: isExpanded
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const _BrandMark(),
                          const SizedBox(width: 12),
                          RichText(
                            text: TextSpan(
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Paynala',
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: ' Facture',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : const _BrandMark(),
            ),
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
                )
                .toList(),
          ),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ── Narrow layout (BottomNavigationBar) ────────────────────────────────────

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
    required this.onFabPressed,
    required this.child,
  });

  final int selectedIndex;
  final List<_NavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onFabPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: onFabPressed,
        tooltip: 'Créer',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Brand mark (gradient Paynala) ──────────────────────────────────────────

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.receipt_long, color: Colors.white, size: 22),
    );
  }
}

// ── Quick create list tile ─────────────────────────────────────────────────

class _QuickCreateTile extends StatelessWidget {
  const _QuickCreateTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
      ),
      title: Text(label),
      onTap: onTap,
    );
  }
}

// ── Navigation destination data ────────────────────────────────────────────

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;
}
