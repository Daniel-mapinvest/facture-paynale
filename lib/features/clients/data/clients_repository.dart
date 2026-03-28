import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/client.dart';

/// Repository for CRUD operations on clients via Supabase.
class ClientsRepository {
  ClientsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'clients';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches all active clients for a company, ordered by name.
  Future<List<Client>> getAll(String companyId) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('company_id', companyId)
          .eq('is_active', true)
          .order('name', ascending: true);

      return data.map((json) => Client.fromJson(json)).toList();
    } catch (e) {
      throw ClientsRepositoryException(
        'Impossible de récupérer la liste des clients : $e',
      );
    }
  }

  /// Fetches a single client by id.
  Future<Client> getById(String id) async {
    try {
      final data = await _client.from(_table).select().eq('id', id).single();
      return Client.fromJson(data);
    } catch (e) {
      throw ClientsRepositoryException(
        'Impossible de récupérer le client : $e',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────

  /// Creates a new client and returns the created record.
  Future<Client> create(Client client) async {
    try {
      final json = client.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final data = await _client.from(_table).insert(json).select().single();
      return Client.fromJson(data);
    } catch (e) {
      throw ClientsRepositoryException(
        'Impossible de créer le client : $e',
      );
    }
  }

  // ── Update ──────────────────────────────────────────────────────────

  /// Updates an existing client and returns the updated record.
  Future<Client> update(Client client) async {
    try {
      final json = client.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final data = await _client
          .from(_table)
          .update(json)
          .eq('id', client.id)
          .select()
          .single();

      return Client.fromJson(data);
    } catch (e) {
      throw ClientsRepositoryException(
        'Impossible de mettre à jour le client : $e',
      );
    }
  }

  // ── Delete (soft) ───────────────────────────────────────────────────

  /// Soft-deletes a client by setting is_active to false.
  Future<void> delete(String id) async {
    try {
      await _client
          .from(_table)
          .update({'is_active': false})
          .eq('id', id);
    } catch (e) {
      throw ClientsRepositoryException(
        'Impossible de supprimer le client : $e',
      );
    }
  }

  // ── Search ──────────────────────────────────────────────────────────

  /// Searches clients by name, email, or phone for a given company.
  Future<List<Client>> search(String query, String companyId) async {
    try {
      final pattern = '%$query%';
      final data = await _client
          .from(_table)
          .select()
          .eq('company_id', companyId)
          .eq('is_active', true)
          .or('name.ilike.$pattern,email.ilike.$pattern,phone.ilike.$pattern')
          .order('name', ascending: true);

      return data.map((json) => Client.fromJson(json)).toList();
    } catch (e) {
      throw ClientsRepositoryException(
        'Erreur lors de la recherche de clients : $e',
      );
    }
  }
}

/// Exception thrown by [ClientsRepository].
class ClientsRepositoryException implements Exception {
  final String message;
  const ClientsRepositoryException(this.message);

  @override
  String toString() => 'ClientsRepositoryException: $message';
}
