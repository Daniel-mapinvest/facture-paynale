import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:facturier_pro/features/collaborators/presentation/providers/collaborators_provider.dart';
import 'package:facturier_pro/shared/models/invitation.dart';
import 'package:facturier_pro/shared/models/profile.dart';

class CollaboratorsScreen extends ConsumerWidget {
  const CollaboratorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(collaboratorsProvider);
    final notifier = ref.read(collaboratorsProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Collaborateurs')),
      floatingActionButton: state.isOwner
          ? FloatingActionButton.extended(
              onPressed: () => _showInviteDialog(context, ref),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Inviter'),
            )
          : null,
      body: state.isLoading && state.members.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: notifier.load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.error != null)
                    Card(
                      color: theme.colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          state.error!,
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ),

                  // ── Membres ─────────────────────────────────────────
                  _Header(
                      icon: Icons.group_outlined,
                      title: 'Membres (${state.members.length})'),
                  const SizedBox(height: 8),
                  ...state.members.map((m) => _MemberTile(
                        member: m,
                        isSelf: m.id == notifier.currentUserId,
                        canManage: state.isOwner,
                        onChangeRole: (role) =>
                            notifier.changeRole(m.id, role),
                        onToggleActive: (active) =>
                            notifier.setActive(m.id, active),
                      )),

                  if (state.isOwner) ...[
                    const SizedBox(height: 24),
                    _Header(
                        icon: Icons.mark_email_unread_outlined,
                        title:
                            'Invitations en attente (${state.pendingInvitations.length})'),
                    const SizedBox(height: 8),
                    if (state.pendingInvitations.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Aucune invitation en attente. Touchez « Inviter » '
                          'pour ajouter un collaborateur par e-mail.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...state.pendingInvitations.map((inv) => _InvitationTile(
                            invitation: inv,
                            onRevoke: () => notifier.revoke(inv.id),
                          )),
                    const SizedBox(height: 16),
                    Text(
                      'La personne invitée rejoint automatiquement votre '
                      'entreprise dès qu\'elle crée un compte avec cet e-mail.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    Text(
                      'Seul le propriétaire de l\'entreprise peut inviter ou '
                      'gérer les collaborateurs.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Future<void> _showInviteDialog(BuildContext context, WidgetRef ref) async {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var role = 'collaborator';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Inviter un collaborateur'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: emailController,
                  autofocus: true,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    hintText: 'collaborateur@exemple.com',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return 'E-mail obligatoire';
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'E-mail invalide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(
                    labelText: 'Rôle',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'collaborator', child: Text('Collaborateur')),
                    DropdownMenuItem(
                        value: 'owner', child: Text('Administrateur')),
                  ],
                  onChanged: (v) => setState(() => role = v ?? 'collaborator'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Inviter'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final ok = await ref
          .read(collaboratorsProvider.notifier)
          .invite(emailController.text, role);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? 'Invitation envoyée à ${emailController.text.trim()}.'
                : ref.read(collaboratorsProvider).error ??
                    'Échec de l\'invitation.'),
            backgroundColor:
                ok ? null : Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
    emailController.dispose();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            )),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.isSelf,
    required this.canManage,
    required this.onChangeRole,
    required this.onToggleActive,
  });

  final Profile member;
  final bool isSelf;
  final bool canManage;
  final ValueChanged<String> onChangeRole;
  final ValueChanged<bool> onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAdmin = member.role == 'owner';
    final name = (member.fullName?.trim().isNotEmpty ?? false)
        ? member.fullName!
        : (member.email ?? 'Membre');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            name.substring(0, 1).toUpperCase(),
            style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
          ),
        ),
        title: Row(
          children: [
            Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
            if (isSelf) ...[
              const SizedBox(width: 6),
              Text('(vous)',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
        subtitle: Text(
          [
            member.email ?? '',
            isAdmin ? 'Administrateur' : 'Collaborateur',
            if (!member.isActive) 'Désactivé',
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
        trailing: (canManage && !isSelf)
            ? PopupMenuButton<String>(
                onSelected: (action) {
                  switch (action) {
                    case 'make_owner':
                      onChangeRole('owner');
                    case 'make_collaborator':
                      onChangeRole('collaborator');
                    case 'activate':
                      onToggleActive(true);
                    case 'deactivate':
                      onToggleActive(false);
                  }
                },
                itemBuilder: (_) => [
                  if (!isAdmin)
                    const PopupMenuItem(
                        value: 'make_owner',
                        child: Text('Promouvoir administrateur')),
                  if (isAdmin)
                    const PopupMenuItem(
                        value: 'make_collaborator',
                        child: Text('Rétrograder collaborateur')),
                  if (member.isActive)
                    const PopupMenuItem(
                        value: 'deactivate',
                        child: Text('Désactiver l\'accès')),
                  if (!member.isActive)
                    const PopupMenuItem(
                        value: 'activate', child: Text('Réactiver l\'accès')),
                ],
              )
            : null,
      ),
    );
  }
}

class _InvitationTile extends StatelessWidget {
  const _InvitationTile({required this.invitation, required this.onRevoke});
  final Invitation invitation;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.hourglass_top_outlined)),
        title: Text(invitation.email, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          invitation.role == 'owner' ? 'Administrateur' : 'Collaborateur',
        ),
        trailing: TextButton(
          onPressed: onRevoke,
          child: Text('Révoquer',
              style: TextStyle(color: theme.colorScheme.error)),
        ),
      ),
    );
  }
}
