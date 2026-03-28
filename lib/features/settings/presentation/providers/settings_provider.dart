import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/shared/models/company.dart';
import 'package:facturier_pro/shared/models/profile.dart';

// ── State ──────────────────────────────────────────────────────────────────

class SettingsState {
  final bool isLoading;
  final String? error;
  final Company? company;
  final Profile? profile;

  const SettingsState({
    this.isLoading = false,
    this.error,
    this.company,
    this.profile,
  });

  SettingsState copyWith({
    bool? isLoading,
    String? error,
    Company? company,
    Profile? profile,
    bool clearError = false,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      company: company ?? this.company,
      profile: profile ?? this.profile,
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
          .from(SupabaseConstants.profilesTable)
          .select()
          .eq('id', userId)
          .single();
      final profile = Profile.fromJson(profileResponse);

      // Load company
      final companyResponse = await _supabase
          .from(SupabaseConstants.businessesTable)
          .select()
          .eq('id', profile.companyId)
          .single();
      final company = Company.fromJson(companyResponse);

      state = state.copyWith(
        isLoading: false,
        profile: profile,
        company: company,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de charger les param\u00e8tres. Veuillez r\u00e9essayer.',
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
        error: 'Impossible de charger le profil.',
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
        state = state.copyWith(isLoading: false, error: 'Utilisateur non connect\u00e9.');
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
        error: 'Impossible de mettre \u00e0 jour le profil. Veuillez r\u00e9essayer.',
      );
      return false;
    }
  }

  // ── Load Company ─────────────────────────────────────────────────────────

  Future<void> loadCompany() async {
    try {
      final profile = state.profile;
      if (profile == null) return;

      final response = await _supabase
          .from(SupabaseConstants.businessesTable)
          .select()
          .eq('id', profile.companyId)
          .single();

      state = state.copyWith(company: Company.fromJson(response));
    } catch (e) {
      state = state.copyWith(
        error: 'Impossible de charger les donn\u00e9es de l\'entreprise.',
      );
    }
  }

  // ── Save Company ─────────────────────────────────────────────────────────

  Future<bool> saveCompany(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final company = state.company;
      if (company == null) {
        state = state.copyWith(isLoading: false, error: 'Entreprise non trouv\u00e9e.');
        return false;
      }

      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from(SupabaseConstants.businessesTable)
          .update(data)
          .eq('id', company.id)
          .select()
          .single();

      state = state.copyWith(
        isLoading: false,
        company: Company.fromJson(response),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de mettre \u00e0 jour l\'entreprise. Veuillez r\u00e9essayer.',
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
        error: 'Impossible de se d\u00e9connecter. Veuillez r\u00e9essayer.',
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
