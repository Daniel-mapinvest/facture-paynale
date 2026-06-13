import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/constants/app_constants.dart';
import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/shared/widgets/confirm_dialog.dart';
import 'package:facturier_pro/features/auth/presentation/providers/auth_provider.dart';
import 'package:facturier_pro/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:facturier_pro/features/clients/presentation/providers/clients_provider.dart';
import 'package:facturier_pro/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:facturier_pro/features/invoices/presentation/providers/invoices_provider.dart';
import 'package:facturier_pro/features/quotes/presentation/providers/quotes_provider.dart';
import 'package:facturier_pro/features/reminders/presentation/providers/reminders_provider.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';
import 'package:facturier_pro/theme/theme_provider.dart';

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
      ref.read(settingsProvider.notifier).loadMyCompanies();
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

  Future<void> _changePassword() async {
    final confirmed = await showDialog<String>(
      context: context,
      builder: (ctx) => const _ChangePasswordDialog(),
    );

    if (confirmed == null || !mounted) return;

    final success =
        await ref.read(settingsProvider.notifier).changePassword(confirmed);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Mot de passe modifié avec succès'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else {
      final error = ref.read(settingsProvider).error;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error ?? 'Impossible de changer le mot de passe.'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _showCompanySwitcher() async {
    // Rafraîchit la liste avant ouverture
    await ref.read(settingsProvider.notifier).loadMyCompanies();
    if (!mounted) return;

    final settings = ref.read(settingsProvider);
    final currentId = settings.profile?.companyId;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Mes entreprises',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in settings.myCompanies)
                      ListTile(
                        leading: CircleAvatar(
                          child: Text(c.name.substring(0, 1).toUpperCase()),
                        ),
                        title: Text(c.name),
                        subtitle: c.city != null ? Text(c.city!) : null,
                        trailing: c.id == currentId
                            ? Icon(
                                Icons.check_circle,
                                color:
                                    Theme.of(sheetContext).colorScheme.primary,
                              )
                            : null,
                        onTap: c.id == currentId
                            ? null
                            : () async {
                                Navigator.pop(sheetContext);
                                await _switchCompany(c.id, c.name);
                              },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.add_business_outlined),
                title: const Text('Créer une nouvelle entreprise'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push(AppRoutes.companySetup);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _switchCompany(String companyId, String companyName) async {
    final success =
        await ref.read(settingsProvider.notifier).switchCompany(companyId);
    if (!mounted) return;

    if (success) {
      // Recharge toutes les données : elles sont scopées sur
      // l'entreprise active.
      ref.invalidate(dashboardProvider);
      ref.invalidate(clientsProvider);
      ref.invalidate(catalogProvider);
      ref.invalidate(quotesListProvider);
      ref.invalidate(invoicesListProvider);
      ref.invalidate(remindersProvider);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Entreprise active : $companyName'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else {
      final error = ref.read(settingsProvider).error;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error ?? 'Impossible de changer d\'entreprise.'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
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
                          title: const Text('E-mail de connexion'),
                          subtitle: Text(
                            ref.watch(currentUserProvider)?.email ??
                                profile?.email ??
                                'Non renseign\u00e9',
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
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.lock_outlined),
                          title: const Text('Mot de passe'),
                          subtitle: const Text('••••••••'),
                          trailing: const Icon(Icons.edit_outlined, size: 20),
                          onTap: _changePassword,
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
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Text(
                              (company?.name ?? 'E')
                                  .substring(0, 1)
                                  .toUpperCase(),
                              style: TextStyle(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(company?.name ?? 'Mon entreprise'),
                          subtitle: Text(
                              company?.email ?? 'Configurer l\'entreprise'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(AppRoutes.companySettings),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.swap_horiz_outlined),
                          title: const Text('Mes entreprises'),
                          subtitle: Text(
                            settings.myCompanies.length > 1
                                ? '${settings.myCompanies.length} entreprises — changer ou en créer'
                                : 'Changer d\'entreprise ou en créer une autre',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _showCompanySwitcher,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.group_outlined),
                          title: const Text('Collaborateurs'),
                          subtitle:
                              const Text('Inviter et gérer votre équipe'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(AppRoutes.collaborators),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Données & comptabilité ──────────────────────────────────
                  _SectionHeader(
                    icon: Icons.table_chart_outlined,
                    title: 'Données & comptabilité',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Export comptable (CSV)'),
                      subtitle:
                          const Text('Factures, paiements et clients en CSV'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.export),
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

                  // ── Apparence Section ─────────────────────────────────────
                  _SectionHeader(
                    icon: Icons.palette_outlined,
                    title: 'Apparence',
                  ),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: SwitchListTile(
                      secondary: Icon(
                        ref.watch(themeProvider) == ThemeMode.dark
                            ? Icons.dark_mode
                            : Icons.light_mode,
                      ),
                      title: const Text('Mode sombre'),
                      value: ref.watch(themeProvider) == ThemeMode.dark,
                      onChanged: (_) {
                        ref.read(themeProvider.notifier).toggle();
                      },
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

// ── Change Password Dialog ──────────────────────────────────────────────────

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Changer le mot de passe'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofocus: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nouveau mot de passe',
                helperText:
                    'Minimum ${AppConstants.minPasswordLength} caractères',
                prefixIcon: const Icon(Icons.lock_outlined),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un mot de passe';
                }
                if (value.length < AppConstants.minPasswordLength) {
                  return 'Minimum ${AppConstants.minPasswordLength} caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Confirmer le mot de passe',
                prefixIcon: const Icon(Icons.lock_outlined),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() => _obscureConfirm = !_obscureConfirm);
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez confirmer le mot de passe';
                }
                if (value != _passwordController.text) {
                  return 'Les mots de passe ne correspondent pas';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Enregistrer'),
        ),
      ],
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
