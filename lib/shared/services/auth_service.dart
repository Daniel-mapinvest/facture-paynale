import 'package:supabase_flutter/supabase_flutter.dart';

/// High-level authentication service that wraps Supabase auth and returns
/// user-friendly error messages in French.
class AuthService {
  AuthService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  // ── Auth state ──────────────────────────────────────────────────────

  /// Returns the currently authenticated user, or `null`.
  User? get currentUser => _client.auth.currentUser;

  /// Whether a user is currently signed in.
  bool get isAuthenticated => currentUser != null;

  /// Stream of authentication state changes.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // ── Sign up ─────────────────────────────────────────────────────────

  /// Creates a new account. Returns the [User] on success.
  ///
  /// Throws an [AuthServiceException] with a French message on failure.
  Future<User?> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );
      return response.user;
    } on AuthException catch (e) {
      throw AuthServiceException(_translateAuthError(e));
    } catch (e) {
      throw AuthServiceException(
        'Une erreur inattendue est survenue lors de la création du compte. '
        'Veuillez réessayer.',
      );
    }
  }

  // ── Sign in ─────────────────────────────────────────────────────────

  /// Signs in with email and password. Returns the [User] on success.
  ///
  /// Throws an [AuthServiceException] with a French message on failure.
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.user;
    } on AuthException catch (e) {
      throw AuthServiceException(_translateAuthError(e));
    } catch (e) {
      throw AuthServiceException(
        'Une erreur inattendue est survenue lors de la connexion. '
        'Veuillez réessayer.',
      );
    }
  }

  // ── Sign out ────────────────────────────────────────────────────────

  /// Signs out the current user.
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthServiceException(_translateAuthError(e));
    } catch (e) {
      throw AuthServiceException(
        'Une erreur est survenue lors de la déconnexion.',
      );
    }
  }

  // ── Password reset ──────────────────────────────────────────────────

  /// Sends a password reset email.
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AuthServiceException(_translateAuthError(e));
    } catch (e) {
      throw AuthServiceException(
        'Impossible d\'envoyer l\'email de réinitialisation. '
        'Veuillez réessayer.',
      );
    }
  }

  // ── Update password ─────────────────────────────────────────────────

  /// Updates the password of the currently signed-in user.
  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw AuthServiceException(_translateAuthError(e));
    } catch (e) {
      throw AuthServiceException(
        'Impossible de mettre à jour le mot de passe. Veuillez réessayer.',
      );
    }
  }

  // ── Error translation ───────────────────────────────────────────────

  /// Translates Supabase [AuthException] messages to French.
  String _translateAuthError(AuthException error) {
    final message = error.message.toLowerCase();

    if (message.contains('invalid login credentials') ||
        message.contains('invalid_credentials')) {
      return 'Adresse e-mail ou mot de passe incorrect.';
    }
    if (message.contains('email not confirmed')) {
      return 'Veuillez confirmer votre adresse e-mail avant de vous connecter.';
    }
    if (message.contains('user already registered') ||
        message.contains('already registered')) {
      return 'Un compte existe déjà avec cette adresse e-mail.';
    }
    if (message.contains('password') && message.contains('weak')) {
      return 'Le mot de passe est trop faible. '
          'Utilisez au moins 8 caractères avec des lettres et des chiffres.';
    }
    if (message.contains('rate limit') || message.contains('too many')) {
      return 'Trop de tentatives. Veuillez patienter quelques minutes '
          'avant de réessayer.';
    }
    if (message.contains('network') || message.contains('socket')) {
      return 'Erreur de connexion réseau. Vérifiez votre connexion internet.';
    }
    if (message.contains('email') && message.contains('invalid')) {
      return 'L\'adresse e-mail saisie n\'est pas valide.';
    }
    if (message.contains('session') && message.contains('expired')) {
      return 'Votre session a expiré. Veuillez vous reconnecter.';
    }
    if (message.contains('user not found')) {
      return 'Aucun compte trouvé avec cette adresse e-mail.';
    }
    if (message.contains('signups not allowed') ||
        message.contains('signup is disabled')) {
      return 'Les inscriptions sont temporairement désactivées.';
    }

    // Fallback
    return 'Une erreur d\'authentification est survenue : ${error.message}';
  }
}

/// Exception thrown by [AuthService] with a user-facing message in French.
class AuthServiceException implements Exception {
  final String message;

  const AuthServiceException(this.message);

  @override
  String toString() => message;
}
