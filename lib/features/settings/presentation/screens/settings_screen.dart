import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/constants/app_constants.dart';
import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/shared/widgets/confirm_dialog.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh data when screen appears
    Future.microtask(() {
      ref.read(settingsProvider.notifier).loadAll();
    });
  }

  Future<void> _editProfileField({
    required String title,
    required String initialValue,
    required Future<bool> Function(String value) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            autofocus: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: title,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.isNotEmpty && mounted) {
      final success = await onSave(result);
      if (mounted && success) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Profil mis \u00e0 jour'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  Future<void> _onSignOut() async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'D\u00e9connexion',
      message: '\u00cates-vous s\u00fbr de vouloir vous d\u00e9connecter ?',
      confirmText: 'Se d\u00e9connecter',
      cancelText: 'Annuler',
      isDestructive: true,
    );

    if (confirmed && mounted) {
      final success = await ref.read(settingsProvider.notifier).signOut();
      if (mounted && success) {
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final profile = settings.profile;
    final company = settings.company;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Param\u00e8tres'),
        centerTitle: true,
      ),
      body: settings.isLoading && profile == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref.read(settingsProvider.notifier).loadAll(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Profile Section ─────────────────────────────────────────
                  _SectionHeader(
                    icon: Icons.person_outlined,
                    title: 'Profil',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.badge_outlined),
                          title: const Text('Nom complet'),
                          subtitle: Text(profile?.fullName ?? 'Non renseign\u00e9'),
                          trailing: const Icon(Icons.edit_outlined, size: 20),
                          onTap: () => _editProfileField(
                            title: 'Nom complet',
                            initialValue: profile?.fullName ?? '',
                            onSave: (value) => ref
                                .read(settingsProvider.notifier)
                                .saveProfile(fullName: value),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('E-mail'),
                          subtitle: Text(profile?.email ?? 'Non renseign\u00e9'),
                          trailing: const Icon(Icons.edit_outlined, size: 20),
                          onTap: () => _editProfileField(
                            title: 'Adresse e-mail',
                            initialValue: profile?.email ?? '',
                            keyboardType: TextInputType.emailAddress,
                            onSave: (value) => ref
                                .read(settingsProvider.notifier)
                                .saveProfile(email: value),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('T\u00e9l\u00e9phone'),
                          subtitle: Text(profile?.phone ?? 'Non renseign\u00e9'),
                          trailing: const Icon(Icons.edit_outlined, size: 20),
                          onTap: () => _editProfileField(
                            title: 'Num\u00e9ro de t\u00e9l\u00e9phone',
                            initialValue: profile?.phone ?? '',
                            keyboardType: TextInputType.phone,
                            onSave: (value) => ref
                                .read(settingsProvider.notifier)
                                .saveProfile(phone: value),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Company Section ─────────────────────────────────────────
                  _SectionHeader(
                    icon: Icons.business_outlined,
                    title: 'Entreprise',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          (company?.name ?? 'E').substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(company?.name ?? 'Mon entreprise'),
                      subtitle: Text(company?.email ?? 'Configurer l\'entreprise'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.companySettings),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Preferences Section ─────────────────────────────────────
                  _SectionHeader(
                    icon: Icons.tune_outlined,
                    title: 'Pr\u00e9f\u00e9rences',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.currency_exchange_outlined),
                          title: const Text('Devise'),
                          subtitle: Text(
                            company != null
                                ? '${company.currency} - ${AppConstants.supportedCurrencies[company.currency]?.name ?? company.currency}'
                                : 'XAF - Franc CFA',
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.percent_outlined),
                          title: const Text('Taux de taxe par d\u00e9faut'),
                          subtitle: Text(
                            '${company?.defaultTaxRate.toStringAsFixed(company.defaultTaxRate == company.defaultTaxRate.roundToDouble() ? 0 : 2) ?? '19.25'} %',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── About Section ───────────────────────────────────────────
                  _SectionHeader(
                    icon: Icons.info_outlined,
                    title: '\u00c0 propos',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.receipt_long),
                          title: const Text('Application'),
                          subtitle: const Text(AppConstants.appName),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.tag),
                          title: const Text('Version'),
                          subtitle: Text(
                            '${AppConstants.appVersion} (${AppConstants.appBuildNumber})',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Sign Out Button ─────────────────────────────────────────
                  OutlinedButton.icon(
                    onPressed: settings.isLoading ? null : _onSignOut,
                    icon: const Icon(Icons.logout),
                    label: const Text('Se d\u00e9connecter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                      minimumSize: const Size(double.infinity, 52),
                      textStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
