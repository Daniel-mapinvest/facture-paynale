import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/invitation.dart';
import 'package:facturier_pro/shared/models/profile.dart';

/// Repository pour la gestion de l'équipe : membres (profils rattachés à
/// l'entreprise) et invitations.
class CollaboratorsRepository {
  CollaboratorsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  // ── Membres ───────────────────────────────────────────────────────────

  /// Liste les membres actifs/inactifs rattachés à une entreprise.
  Future<List<Profile>> getMembers(String companyId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('company_id', companyId)
        .order('created_at', ascending: true);
    return (data as List).map((j) => Profile.fromJson(j)).toList();
  }

  /// Change le rôle d'un membre.
  Future<void> updateMemberRole(String profileId, String role) async {
    await _client
        .from('profiles')
        .update({'role': role, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', profileId);
  }

  /// Active ou désactive l'accès d'un membre.
  Future<void> setMemberActive(String profileId, bool active) async {
    await _client
        .from('profiles')
        .update({
          'is_active': active,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', profileId);
  }

  // ── Invitations ───────────────────────────────────────────────────────

  /// Liste les invitations d'une entreprise (les plus récentes d'abord).
  Future<List<Invitation>> getInvitations(String companyId) async {
    final data = await _client
        .from('invitations')
        .select()
        .eq('company_id', companyId)
        .order('created_at', ascending: false);
    return (data as List).map((j) => Invitation.fromJson(j)).toList();
  }

  /// Crée (ou ré-active) une invitation par email.
  Future<Invitation> invite({
    required String companyId,
    required String email,
    required String role,
  }) async {
    final userId = _client.auth.currentUser?.id;
    final normalized = email.trim().toLowerCase();

    final data = await _client
        .from('invitations')
        .upsert(
          {
            'company_id': companyId,
            'email': normalized,
            'role': role,
            'status': 'pending',
            'invited_by': userId,
            'accepted_at': null,
          },
          onConflict: 'company_id,email',
        )
        .select()
        .single();
    return Invitation.fromJson(data);
  }

  /// Révoque une invitation en attente.
  Future<void> revokeInvitation(String invitationId) async {
    await _client
        .from('invitations')
        .update({'status': 'revoked'})
        .eq('id', invitationId);
  }
}
