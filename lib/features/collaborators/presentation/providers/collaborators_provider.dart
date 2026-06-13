import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/features/collaborators/data/collaborators_repository.dart';
import 'package:facturier_pro/shared/models/invitation.dart';
import 'package:facturier_pro/shared/models/profile.dart';

class CollaboratorsState {
  final bool isLoading;
  final String? error;
  final List<Profile> members;
  final List<Invitation> invitations;
  final String? companyId;
  final bool isOwner;

  const CollaboratorsState({
    this.isLoading = false,
    this.error,
    this.members = const [],
    this.invitations = const [],
    this.companyId,
    this.isOwner = false,
  });

  /// Invitations en attente uniquement.
  List<Invitation> get pendingInvitations =>
      invitations.where((i) => i.status == 'pending').toList();

  CollaboratorsState copyWith({
    bool? isLoading,
    String? error,
    List<Profile>? members,
    List<Invitation>? invitations,
    String? companyId,
    bool? isOwner,
    bool clearError = false,
  }) {
    return CollaboratorsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      members: members ?? this.members,
      invitations: invitations ?? this.invitations,
      companyId: companyId ?? this.companyId,
      isOwner: isOwner ?? this.isOwner,
    );
  }
}

class CollaboratorsNotifier extends StateNotifier<CollaboratorsState> {
  CollaboratorsNotifier(this._repo) : super(const CollaboratorsState()) {
    load();
  }

  final CollaboratorsRepository _repo;
  static final _supabase = Supabase.instance.client;

  String? get currentUserId => _supabase.auth.currentUser?.id;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw 'Session expirée.';

      // Entreprise active + vérifie si l'utilisateur en est propriétaire.
      final profile = await _supabase
          .from('profiles')
          .select('company_id')
          .eq('id', userId)
          .single();
      final companyId = profile['company_id'] as String?;
      if (companyId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Aucune entreprise active.',
        );
        return;
      }

      final company = await _supabase
          .from('companies')
          .select('owner_id')
          .eq('id', companyId)
          .single();
      final isOwner = company['owner_id'] == userId;

      final members = await _repo.getMembers(companyId);
      final invitations =
          isOwner ? await _repo.getInvitations(companyId) : <Invitation>[];

      state = state.copyWith(
        isLoading: false,
        companyId: companyId,
        isOwner: isOwner,
        members: members,
        invitations: invitations,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e is String ? e : friendlyError(e, "charger l'équipe"),
      );
    }
  }

  Future<bool> invite(String email, String role) async {
    final companyId = state.companyId;
    if (companyId == null) return false;
    try {
      await _repo.invite(companyId: companyId, email: email, role: role);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, 'envoyer l\'invitation'));
      return false;
    }
  }

  Future<bool> revoke(String invitationId) async {
    try {
      await _repo.revokeInvitation(invitationId);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, "révoquer l'invitation"));
      return false;
    }
  }

  Future<bool> changeRole(String profileId, String role) async {
    try {
      await _repo.updateMemberRole(profileId, role);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, 'changer le rôle'));
      return false;
    }
  }

  Future<bool> setActive(String profileId, bool active) async {
    try {
      await _repo.setMemberActive(profileId, active);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, "modifier l'accès"));
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final collaboratorsProvider =
    StateNotifierProvider<CollaboratorsNotifier, CollaboratorsState>((ref) {
  return CollaboratorsNotifier(CollaboratorsRepository());
});
