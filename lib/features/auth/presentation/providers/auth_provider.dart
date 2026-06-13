import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Sign Up Result ─────────────────────────────────────────────────────────

enum SignUpResult {
  /// Compte créé et session ouverte (confirmation email désactivée).
  success,

  /// Compte créé mais l'utilisateur doit confirmer son email avant
  /// de pouvoir se connecter (pas de session retournée par Supabase).
  needsEmailConfirmation,

  failure,
}

// ── State ──────────────────────────────────────────────────────────────────

class AuthState {
  final bool isLoading;
  final String? error;
  final User? user;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    User? user,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      user: clearUser ? null : (user ?? this.user),
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(user: _client.auth.currentUser));

  static final _client = Supabase.instance.client;

  // ── Sign In ──────────────────────────────────────────────────────────────

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = state.copyWith(isLoading: false, user: response.user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _translateAuthError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue. Veuillez réessayer.',
      );
      return false;
    }
  }

  // ── Sign Up ──────────────────────────────────────────────────────────────

  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.session == null) {
        // Pas de session : Supabase attend la confirmation de l'email.
        state = state.copyWith(isLoading: false, clearUser: true);
        return SignUpResult.needsEmailConfirmation;
      }
      state = state.copyWith(isLoading: false, user: response.user);
      return SignUpResult.success;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _translateAuthError(e),
      );
      return SignUpResult.failure;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue. Veuillez réessayer.',
      );
      return SignUpResult.failure;
    }
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _client.auth.signOut();
      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de se déconnecter. Veuillez réessayer.',
      );
    }
  }

  // ── Reset Password ──────────────────────────────────────────────────────

  Future<bool> resetPassword({required String email}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _client.auth.resetPasswordForEmail(email);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _translateAuthError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue. Veuillez réessayer.',
      );
      return false;
    }
  }

  // ── Update Password ──────────────────────────────────────────────────────
  // Utilisé après le clic sur le lien "mot de passe oublié" : l'utilisateur
  // arrive avec une session de récupération et définit son nouveau mot de passe.

  Future<bool> updatePassword(String newPassword) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      state = state.copyWith(isLoading: false, user: response.user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _translateAuthError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue. Veuillez réessayer.',
      );
      return false;
    }
  }

  // ── Clear Error ──────────────────────────────────────────────────────────

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  // ── Error Translation ───────────────────────────────────────────────────

  String _translateAuthError(AuthException e) {
    final message = e.message.toLowerCase();

    if (message.contains('invalid login credentials') ||
        message.contains('invalid_credentials')) {
      return 'Adresse e-mail ou mot de passe incorrect.';
    }
    if (message.contains('email not confirmed')) {
      return 'Veuillez confirmer votre adresse e-mail avant de vous connecter.';
    }
    if (message.contains('user already registered') ||
        message.contains('already registered')) {
      return 'Un compte avec cette adresse e-mail existe déjà.';
    }
    if (message.contains('email rate limit') ||
        message.contains('rate limit')) {
      return 'Trop de tentatives. Veuillez patienter quelques minutes.';
    }
    if (message.contains('different') && message.contains('password')) {
      return 'Le nouveau mot de passe doit être différent de l\'ancien.';
    }
    if (message.contains('password') && message.contains('weak')) {
      return 'Le mot de passe est trop faible. Utilisez au moins 8 caractères.';
    }
    if (message.contains('network') || message.contains('socket')) {
      return 'Erreur de connexion. Vérifiez votre accès Internet.';
    }

    return 'Erreur d\'authentification : ${e.message}';
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Convenience provider that exposes the current Supabase user (or null).
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});
