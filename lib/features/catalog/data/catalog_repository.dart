import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/catalog_item.dart';

/// Repository for CRUD operations on catalog items via Supabase.
class CatalogRepository {
  CatalogRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'catalog_items';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches all active catalog items for a company, ordered by name.
  Future<List<CatalogItem>> getAll(String companyId) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('company_id', companyId)
          .eq('is_active', true)
          .order('name', ascending: true);

      return data.map((json) => CatalogItem.fromJson(json)).toList();
    } catch (e) {
      throw CatalogRepositoryException(
        'Impossible de récupérer le catalogue : $e',
      );
    }
  }

  /// Fetches a single catalog item by id.
  Future<CatalogItem> getById(String id) async {
    try {
      final data = await _client.from(_table).select().eq('id', id).single();
      return CatalogItem.fromJson(data);
    } catch (e) {
      throw CatalogRepositoryException(
        'Impossible de récupérer l\'article : $e',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────

  /// Creates a new catalog item and returns the created record.
  Future<CatalogItem> create(CatalogItem item) async {
    try {
      final json = item.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final data = await _client.from(_table).insert(json).select().single();
      return CatalogItem.fromJson(data);
    } catch (e) {
      throw CatalogRepositoryException(
        'Impossible de créer l\'article : $e',
      );
    }
  }

  // ── Update ──────────────────────────────────────────────────────────

  /// Updates an existing catalog item and returns the updated record.
  Future<CatalogItem> update(CatalogItem item) async {
    try {
      final json = item.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final data = await _client
          .from(_table)
          .update(json)
          .eq('id', item.id)
          .select()
          .single();

      return CatalogItem.fromJson(data);
    } catch (e) {
      throw CatalogRepositoryException(
        'Impossible de mettre à jour l\'article : $e',
      );
    }
  }

  // ── Delete (soft) ───────────────────────────────────────────────────

  /// Soft-deletes a catalog item by setting is_active to false.
  Future<void> delete(String id) async {
    try {
      await _client
          .from(_table)
          .update({'is_active': false})
          .eq('id', id);
    } catch (e) {
      throw CatalogRepositoryException(
        'Impossible de supprimer l\'article : $e',
      );
    }
  }

  // ── Filter ──────────────────────────────────────────────────────────

  /// Filters catalog items by type ('product' or 'service') for a company.
  Future<List<CatalogItem>> filterByType(
    String type,
    String companyId,
  ) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('company_id', companyId)
          .eq('is_active', true)
          .eq('item_type', type)
          .order('name', ascending: true);

      return data.map((json) => CatalogItem.fromJson(json)).toList();
    } catch (e) {
      throw CatalogRepositoryException(
        'Erreur lors du filtrage du catalogue : $e',
      );
    }
  }
}

/// Exception thrown by [CatalogRepository].
class CatalogRepositoryException implements Exception {
  final String message;
  const CatalogRepositoryException(this.message);

  @override
  String toString() => 'CatalogRepositoryException: $message';
}
