import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/quote.dart';
import 'package:facturier_pro/shared/models/quote_item.dart';

/// Repository for CRUD operations on quotes and their line items via Supabase.
class QuotesRepository {
  QuotesRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _quotesTable = 'quotes';
  static const _itemsTable = 'quote_items';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches all quotes for a company, optionally filtered by status.
  ///
  /// Results are ordered by issue date descending (most recent first).
  Future<List<Quote>> getAll(
    String companyId, {
    String? status,
  }) async {
    try {
      var query = _client
          .from(_quotesTable)
          .select('*, clients(*), quote_items(*)')
          .eq('company_id', companyId);

      if (status != null) {
        query = query.eq('status', status);
      }

      final data = await query.order('issue_date', ascending: false);

      return data.map((json) => Quote.fromJson(json)).toList();
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de récupérer les devis : $e',
      );
    }
  }

  /// Fetches a single quote by id, including its items and client.
  Future<Quote> getById(String id) async {
    try {
      final data = await _client
          .from(_quotesTable)
          .select('*, clients(*), quote_items(*)')
          .eq('id', id)
          .single();

      return Quote.fromJson(data);
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de récupérer le devis : $e',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────

  /// Creates a quote with its line items.
  ///
  /// Uses an RPC call to generate the next quote number, then inserts
  /// the quote and its items.
  Future<Quote> create(Quote quote, List<QuoteItem> items) async {
    try {
      // Generate unique quote number via RPC
      final numberResult = await _client.rpc(
        'generate_quote_number',
        params: {'p_company_id': quote.companyId},
      );
      final quoteNumber = numberResult as String;

      // Prepare and insert the quote
      final quoteJson = quote.toJson();
      quoteJson.remove('id');
      quoteJson.remove('created_at');
      quoteJson.remove('updated_at');
      quoteJson['quote_number'] = quoteNumber;

      final insertedQuote = await _client
          .from(_quotesTable)
          .insert(quoteJson)
          .select()
          .single();

      final quoteId = insertedQuote['id'] as String;

      // Insert all line items
      if (items.isNotEmpty) {
        final itemsJson = items.map((item) {
          final json = item.toJson();
          json.remove('id');
          json.remove('created_at');
          json['quote_id'] = quoteId;
          return json;
        }).toList();

        await _client.from(_itemsTable).insert(itemsJson);
      }

      // Return the complete quote with relations
      return getById(quoteId);
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de créer le devis : $e',
      );
    }
  }

  // ── Update ──────────────────────────────────────────────────────────

  /// Updates a quote and replaces its line items.
  ///
  /// Deletes all existing items for the quote, then inserts the new ones.
  Future<Quote> update(Quote quote, List<QuoteItem> items) async {
    try {
      final quoteJson = quote.toJson();
      quoteJson.remove('id');
      quoteJson.remove('created_at');
      quoteJson.remove('updated_at');

      await _client
          .from(_quotesTable)
          .update(quoteJson)
          .eq('id', quote.id);

      // Replace items: delete old, insert new
      await _client.from(_itemsTable).delete().eq('quote_id', quote.id);

      if (items.isNotEmpty) {
        final itemsJson = items.map((item) {
          final json = item.toJson();
          json.remove('id');
          json.remove('created_at');
          json['quote_id'] = quote.id;
          return json;
        }).toList();

        await _client.from(_itemsTable).insert(itemsJson);
      }

      return getById(quote.id);
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de mettre à jour le devis : $e',
      );
    }
  }

  // ── Status ──────────────────────────────────────────────────────────

  /// Updates the status of a quote.
  Future<Quote> updateStatus(String quoteId, String status) async {
    try {
      await _client
          .from(_quotesTable)
          .update({'status': status})
          .eq('id', quoteId);

      return getById(quoteId);
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de mettre à jour le statut du devis : $e',
      );
    }
  }

  // ── Delete (soft) ───────────────────────────────────────────────────

  /// Soft-deletes a quote by updating its status to 'cancelled'.
  Future<void> delete(String id) async {
    try {
      await _client
          .from(_quotesTable)
          .update({'status': 'cancelled'})
          .eq('id', id);
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de supprimer le devis : $e',
      );
    }
  }

  // ── Convert to Invoice ──────────────────────────────────────────────

  /// Converts a quote to an invoice via a server-side RPC call.
  ///
  /// The RPC function handles creating the invoice, copying items,
  /// generating the invoice number, and marking the quote as converted.
  /// Returns the id of the newly created invoice.
  Future<String> convertToInvoice(String quoteId) async {
    try {
      final result = await _client.rpc(
        'convert_quote_to_invoice',
        params: {'p_quote_id': quoteId},
      );

      final invoiceId = result as String;
      return invoiceId;
    } catch (e) {
      throw QuotesRepositoryException(
        'Impossible de convertir le devis en facture : $e',
      );
    }
  }
}

/// Exception thrown by [QuotesRepository].
class QuotesRepositoryException implements Exception {
  final String message;
  const QuotesRepositoryException(this.message);

  @override
  String toString() => 'QuotesRepositoryException: $message';
}
