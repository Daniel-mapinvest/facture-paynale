import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/shared/models/business_document.dart';

/// Repository CRUD pour les documents secondaires (bons de livraison /
/// bons de commande) et leurs lignes, via Supabase.
class DocumentsRepository {
  DocumentsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'documents';
  static const _itemsTable = 'document_items';

  Future<List<BusinessDocument>> getAll(
    String companyId, {
    required String kind,
    String? status,
  }) async {
    try {
      var query = _client
          .from(_table)
          .select('*, clients(*), document_items(*)')
          .eq('company_id', companyId)
          .eq('kind', kind);

      if (status != null) {
        query = query.eq('status', status);
      }

      final data = await query.order('issue_date', ascending: false);
      return (data as List)
          .map((j) => BusinessDocument.fromJson(j))
          .toList();
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de récupérer les documents : $e',
      );
    }
  }

  Future<BusinessDocument> getById(String id) async {
    try {
      final data = await _client
          .from(_table)
          .select('*, clients(*), document_items(*)')
          .eq('id', id)
          .single();
      return BusinessDocument.fromJson(data);
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de récupérer le document : $e',
      );
    }
  }

  /// Crée un document avec ses lignes. Le numéro est généré côté serveur.
  Future<BusinessDocument> create({
    required String companyId,
    required String clientId,
    required String kind,
    required String status,
    required DateTime issueDate,
    DateTime? dueDate,
    required Map<String, dynamic> totals,
    required List<Map<String, dynamic>> items,
    double globalDiscountPercent = 0,
    double globalDiscountAmount = 0,
    String? notes,
    String? terms,
  }) async {
    try {
      final number = await _client.rpc(
        'generate_document_number',
        params: {'p_company_id': companyId, 'p_kind': kind},
      ) as String;

      final id = const Uuid().v4();
      final userId = _client.auth.currentUser?.id;

      await _client.from(_table).insert({
        'id': id,
        'company_id': companyId,
        'client_id': clientId,
        'kind': kind,
        'document_number': number,
        'status': status,
        'issue_date': issueDate.toIso8601String().split('T').first,
        'due_date': dueDate?.toIso8601String().split('T').first,
        ...totals,
        'global_discount_percent': globalDiscountPercent,
        'global_discount_amount': globalDiscountAmount,
        'notes': notes,
        'terms': terms,
        'created_by': userId,
      });

      if (items.isNotEmpty) {
        await _client.from(_itemsTable).insert(
              items.map((i) => {...i, 'document_id': id}).toList(),
            );
      }

      return getById(id);
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de créer le document : $e',
      );
    }
  }

  /// Met à jour un document et remplace ses lignes.
  Future<BusinessDocument> update({
    required String id,
    required String clientId,
    required String status,
    required DateTime issueDate,
    DateTime? dueDate,
    required Map<String, dynamic> totals,
    required List<Map<String, dynamic>> items,
    double globalDiscountPercent = 0,
    double globalDiscountAmount = 0,
    String? notes,
    String? terms,
  }) async {
    try {
      await _client.from(_table).update({
        'client_id': clientId,
        'status': status,
        'issue_date': issueDate.toIso8601String().split('T').first,
        'due_date': dueDate?.toIso8601String().split('T').first,
        ...totals,
        'global_discount_percent': globalDiscountPercent,
        'global_discount_amount': globalDiscountAmount,
        'notes': notes,
        'terms': terms,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      await _client.from(_itemsTable).delete().eq('document_id', id);
      if (items.isNotEmpty) {
        await _client.from(_itemsTable).insert(
              items.map((i) => {...i, 'document_id': id}).toList(),
            );
      }

      return getById(id);
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de mettre à jour le document : $e',
      );
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _client.from(_table).update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de mettre à jour le statut : $e',
      );
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from(_table).delete().eq('id', id);
    } catch (e) {
      throw DocumentsRepositoryException(
        'Impossible de supprimer le document : $e',
      );
    }
  }
}

class DocumentsRepositoryException implements Exception {
  final String message;
  const DocumentsRepositoryException(this.message);

  @override
  String toString() => 'DocumentsRepositoryException: $message';
}
