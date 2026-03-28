import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/company.dart';

/// Repository for company (business profile) operations via Supabase.
class CompanyRepository {
  CompanyRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'companies';
  static const _storageBucket = 'company-assets';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches a company by its id.
  Future<Company> getById(String id) async {
    try {
      final data = await _client.from(_table).select().eq('id', id).single();
      return Company.fromJson(data);
    } catch (e) {
      throw CompanyRepositoryException(
        'Impossible de récupérer les informations de l\'entreprise : $e',
      );
    }
  }

  // ── Update ──────────────────────────────────────────────────────────

  /// Updates a company record and returns the updated object.
  Future<Company> update(Company company) async {
    try {
      final json = company.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final data = await _client
          .from(_table)
          .update(json)
          .eq('id', company.id)
          .select()
          .single();

      return Company.fromJson(data);
    } catch (e) {
      throw CompanyRepositoryException(
        'Impossible de mettre à jour les informations de l\'entreprise : $e',
      );
    }
  }

  // ── Logo upload ─────────────────────────────────────────────────────

  /// Uploads a company logo image and updates the company record.
  ///
  /// [companyId] - the company to update.
  /// [bytes]     - the raw image bytes.
  /// [fileName]  - the original file name (used for extension detection).
  ///
  /// Returns the public URL of the uploaded logo.
  Future<String> uploadLogo({
    required String companyId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final extension = _extractExtension(fileName);
      final path = '$companyId/logo.$extension';

      await _client.storage.from(_storageBucket).uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(
          contentType: _mimeType(extension),
          upsert: true,
        ),
      );

      final publicUrl =
          _client.storage.from(_storageBucket).getPublicUrl(path);

      // Update the company record with the new logo URL
      await _client
          .from(_table)
          .update({'logo_url': publicUrl})
          .eq('id', companyId);

      return publicUrl;
    } catch (e) {
      throw CompanyRepositoryException(
        'Impossible de télécharger le logo : $e',
      );
    }
  }

  // ── Signature upload ────────────────────────────────────────────────

  /// Uploads a company signature image and updates the company record.
  ///
  /// Returns the public URL of the uploaded signature.
  Future<String> uploadSignature({
    required String companyId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final extension = _extractExtension(fileName);
      final path = '$companyId/signature.$extension';

      await _client.storage.from(_storageBucket).uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(
          contentType: _mimeType(extension),
          upsert: true,
        ),
      );

      final publicUrl =
          _client.storage.from(_storageBucket).getPublicUrl(path);

      await _client
          .from(_table)
          .update({'signature_url': publicUrl})
          .eq('id', companyId);

      return publicUrl;
    } catch (e) {
      throw CompanyRepositoryException(
        'Impossible de télécharger la signature : $e',
      );
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────

  String _extractExtension(String fileName) {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : 'png';
  }

  String _mimeType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Exception thrown by [CompanyRepository].
class CompanyRepositoryException implements Exception {
  final String message;
  const CompanyRepositoryException(this.message);

  @override
  String toString() => 'CompanyRepositoryException: $message';
}
