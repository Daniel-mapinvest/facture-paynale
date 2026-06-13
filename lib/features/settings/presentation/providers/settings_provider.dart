import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/shared/models/company.dart';
import 'package:facturier_pro/shared/models/profile.dart';

// ── State ──────────────────────────────────────────────────────────────────

class SettingsState {
  final bool isLoading;
  final String? error;
  final Company? company;
  final Profile? profile;

  /// Toutes les entreprises possédées par l'utilisateur (multi-entreprises).
  final List<Company> myCompanies;

  const SettingsState({
    this.isLoading = false,
    this.error,
    this.company,
    this.profile,
    this.myCompanies = const [],
  });

  SettingsState copyWith({
    bool? isLoading,
    String? error,
    Company? company,
    Profile? profile,
    List<Company>? myCompanies,
    bool clearError = false,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      company: company ?? this.company,
      profile: profile ?? this.profile,
      myCompanies: myCompanies ?? this.myCompanies,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    loadAll();
  }

  static final _supabase = Supabase.instance.client;

  // ── Load All ─────────────────────────────────────────────────────────────

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Utilisateur non connect\u00e9.',
        );
        return;
      }

      // Load profile
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      final profile = Profile.fromJson(profileResponse);

      // Load company
      if (profile.companyId == null) {
        state = state.copyWith(isLoading: false, profile: profile);
        return;
      }
      final companyResponse = await _supabase
          .from('companies')
          .select()
          .eq('id', profile.companyId!)
          .maybeSingle();
      if (companyResponse == null) {
        state = state.copyWith(
          isLoading: false,
          profile: profile,
          error: 'Entreprise introuvable (id=${profile.companyId}). '
              'Vérifiez que le setup a bien été effectué.',
        );
        return;
      }
      final company = Company.fromJson(companyResponse);

      state = state.copyWith(
        isLoading: false,
        profile: profile,
        company: company,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les paramètres'),
      );
    }
  }

  // ── Load Profile ─────────────────────────────────────────────────────────

  Future<void> loadProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from(SupabaseConstants.profilesTable)
          .select()
          .eq('id', userId)
          .single();

      state = state.copyWith(profile: Profile.fromJson(response));
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'charger le profil'),
      );
    }
  }

  // ── Save Profile ─────────────────────────────────────────────────────────

  Future<bool> saveProfile({
    String? fullName,
    String? email,
    String? phone,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(
            isLoading: false, error: 'Utilisateur non connecté.');
        return false;
      }

      final data = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (fullName != null) data['full_name'] = fullName;
      if (email != null) data['email'] = email;
      if (phone != null) data['phone'] = phone;

      final response = await _supabase
          .from(SupabaseConstants.profilesTable)
          .update(data)
          .eq('id', userId)
          .select()
          .single();

      state = state.copyWith(
        isLoading: false,
        profile: Profile.fromJson(response),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'mettre à jour le profil'),
      );
      return false;
    }
  }

  // ── Multi-entreprises ─────────────────────────────────────────────────────

  /// Charge toutes les entreprises de l'utilisateur (le RLS limite déjà
  /// aux entreprises possédées + l'entreprise active).
  Future<void> loadMyCompanies() async {
    try {
      final response = await _supabase
          .from(SupabaseConstants.companiesTable)
          .select()
          .order('name');
      final companies = (response as List)
          .map((json) => Company.fromJson(json as Map<String, dynamic>))
          .toList();
      state = state.copyWith(myCompanies: companies);
    } catch (_) {
      // Liste non bloquante : on garde l'état courant.
    }
  }

  /// Bascule l'entreprise active du profil. Les écrans appelants doivent
  /// ensuite invalider leurs providers pour recharger les données.
  Future<bool> switchCompany(String companyId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      await _supabase
          .from(SupabaseConstants.profilesTable)
          .update({'company_id': companyId}).eq('id', userId);
      await loadAll();
      await loadMyCompanies();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, "changer d\'entreprise"),
      );
      return false;
    }
  }

  // ── Change Password ──────────────────────────────────────────────────────

  Future<bool> changePassword(String newPassword) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      String error;
      if (message.contains('same') && message.contains('password')) {
        error =
            'Le nouveau mot de passe doit être différent de l\'ancien.';
      } else if (message.contains('weak') || message.contains('at least')) {
        error = 'Le mot de passe est trop faible. Utilisez au moins '
            '8 caractères.';
      } else {
        error = 'Impossible de changer le mot de passe : ${e.message}';
      }
      state = state.copyWith(isLoading: false, error: error);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'changer le mot de passe'),
      );
      return false;
    }
  }

  // ── Load Company ─────────────────────────────────────────────────────────

  Future<void> loadCompany() async {
    try {
      final profile = state.profile;
      if (profile == null || profile.companyId == null) return;

      final response = await _supabase
          .from(SupabaseConstants.companiesTable)
          .select()
          .eq('id', profile.companyId!)
          .maybeSingle();

      if (response != null) {
        state = state.copyWith(company: Company.fromJson(response));
      }
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur chargement entreprise: ${e.toString()}',
      );
    }
  }

  // ── Save Company ─────────────────────────────────────────────────────────

  Future<bool> saveCompany(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final existingCompany = state.company;

      data['updated_at'] = DateTime.now().toIso8601String();

      if (existingCompany != null) {
        // UPDATE existing company
        final response = await _supabase
            .from('companies')
            .update(data)
            .eq('id', existingCompany.id)
            .select()
            .single();

        state = state.copyWith(
          isLoading: false,
          company: Company.fromJson(response),
        );
      } else {
        // CREATE new company: generate ID locally, insert without SELECT to avoid RLS SELECT conflict
        final companyId = const Uuid().v4();
        data['id'] = companyId;

        await _supabase.from('companies').insert(data);

        // Link to profile FIRST so SELECT policy passes afterwards
        await _supabase
            .from('profiles')
            .update({'company_id': companyId})
            .eq('id', userId);

        // Now we can safely read the company back
        final response = await _supabase
            .from('companies')
            .select()
            .eq('id', companyId)
            .single();

        state = state.copyWith(
          isLoading: false,
          company: Company.fromJson(response),
          profile: state.profile?.copyWith(companyId: companyId),
        );
      }

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────

  Future<bool> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _supabase.auth.signOut();
      state = const SettingsState();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'se déconnecter'),
      );
      return false;
    }
  }

  // ── Clear Error ──────────────────────────────────────────────────────────

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

/// Convenience provider for the current company.
final currentCompanyProvider = Provider<Company?>((ref) {
  return ref.watch(settingsProvider).company;
});

/// Convenience provider for the current profile.
final currentProfileProvider = Provider<Profile?>((ref) {
  return ref.watch(settingsProvider).profile;
});
