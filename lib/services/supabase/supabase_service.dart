import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Singleton service that initializes and provides access to the Supabase client.
///
/// Call [SupabaseService.initialize] once during app startup, then use
/// [SupabaseService.instance] to access the service anywhere.
class SupabaseService {
  SupabaseService._();

  static SupabaseService? _instance;

  /// Returns the singleton instance. Throws if [initialize] has not been called.
  static SupabaseService get instance {
    if (_instance == null) {
      throw StateError(
        'SupabaseService has not been initialized. '
        'Call SupabaseService.initialize() first.',
      );
    }
    return _instance!;
  }

  /// Initializes Supabase and creates the singleton instance.
  ///
  /// Must be called once before accessing [instance], typically in `main()`.
  static Future<SupabaseService> initialize({
    required String url,
    required String anonKey,
  }) async {
    if (_instance != null) return _instance!;

    await Supabase.initialize(url: url, anonKey: anonKey);
    _instance = SupabaseService._();
    return _instance!;
  }

  // ── Client accessor ─────────────────────────────────────────────────

  /// The underlying Supabase client for direct database/storage access.
  SupabaseClient get client => Supabase.instance.client;

  // ── Auth helpers ────────────────────────────────────────────────────

  /// Creates a new user account with email and password.
  ///
  /// Returns the [AuthResponse] on success. Throws on failure.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  /// Signs in a user with email and password.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    await client.auth.signOut();
  }

  /// Sends a password reset email.
  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  /// Returns the currently authenticated user, or `null` if not signed in.
  User? get currentUser => client.auth.currentUser;

  /// Stream of authentication state changes (sign-in, sign-out, token refresh).
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // ── Storage helpers ─────────────────────────────────────────────────

  /// Uploads a file to a Supabase Storage bucket.
  ///
  /// [bucket] - the storage bucket name (e.g. 'logos', 'signatures').
  /// [path]   - the file path inside the bucket (e.g. 'company-id/logo.png').
  /// [bytes]  - the raw file bytes.
  /// [contentType] - MIME type (e.g. 'image/png').
  ///
  /// Returns the public URL of the uploaded file.
  Future<String> uploadFile({
    required String bucket,
    required String path,
    required Uint8List bytes,
    String contentType = 'application/octet-stream',
  }) async {
    await client.storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: true,
      ),
    );

    final publicUrl = client.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  }
}
