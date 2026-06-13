import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/core/utils/calculation_utils.dart';
import 'package:facturier_pro/shared/models/quote.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';
import 'package:facturier_pro/shared/widgets/line_items_editor.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Quotes List
// ══════════════════════════════════════════════════════════════════════════════

class QuotesListState {
  final bool isLoading;
  final String? error;
  final List<Quote> quotes;
  final String searchQuery;
  final String? statusFilter; // null = all

  const QuotesListState({
    this.isLoading = false,
    this.error,
    this.quotes = const [],
    this.searchQuery = '',
    this.statusFilter,
  });

  List<Quote> get filteredQuotes {
    var result = quotes;

    if (statusFilter != null) {
      result = result.where((q) => q.status == statusFilter).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((q) {
        return q.quoteNumber.toLowerCase().contains(query) ||
            (q.client?.name.toLowerCase().contains(query) ?? false) ||
            (q.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }

  QuotesListState copyWith({
    bool? isLoading,
    String? error,
    List<Quote>? quotes,
    String? searchQuery,
    String? statusFilter,
    bool clearError = false,
    bool clearFilter = false,
  }) {
    return QuotesListState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      quotes: quotes ?? this.quotes,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    );
  }
}

class QuotesListNotifier extends StateNotifier<QuotesListState> {
  QuotesListNotifier() : super(const QuotesListState()) {
    loadQuotes();
  }

  static final _supabase = Supabase.instance.client;

  Future<void> loadQuotes() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.quotesTable)
          .select('*, clients(*), quote_items(*)')
          .order('created_at', ascending: false);

      final quotes =
          (response as List).map((json) => Quote.fromJson(json)).toList();

      state = state.copyWith(isLoading: false, quotes: quotes);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les devis'),
      );
    }
  }

  Future<bool> updateStatus(String quoteId, String newStatus) async {
    try {
      await _supabase.from(SupabaseConstants.quotesTable).update({
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', quoteId);

      final quotes = state.quotes.map((q) {
        if (q.id == quoteId) return q.copyWith(status: newStatus);
        return q;
      }).toList();

      state = state.copyWith(quotes: quotes);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'mettre à jour le statut'),
      );
      return false;
    }
  }

  Future<bool> deleteQuote(String quoteId) async {
    try {
      await _supabase
          .from(SupabaseConstants.quotesTable)
          .delete()
          .eq('id', quoteId);

      final quotes = state.quotes.where((q) => q.id != quoteId).toList();
      state = state.copyWith(quotes: quotes);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'supprimer le devis'),
      );
      return false;
    }
  }

  /// Duplicates a quote (creates a new draft with the same data and items).
  Future<String?> duplicateQuote(Quote source) async {
    try {
      final newId = const Uuid().v4();
      final now = DateTime.now();
      final companyId = source.companyId;

      // Generate a new quote number
      String quoteNumber;
      try {
        final result = await _supabase.rpc(
          SupabaseConstants.rpcGenerateQuoteNumber,
          params: {'p_company_id': companyId},
        );
        quoteNumber = result as String;
      } catch (_) {
        quoteNumber = 'DEV-${now.millisecondsSinceEpoch}';
      }

      // Insert the new quote as a fresh draft
      await _supabase.from(SupabaseConstants.quotesTable).insert({
        'id': newId,
        'company_id': companyId,
        'client_id': source.clientId,
        'quote_number': quoteNumber,
        'status': 'draft',
        'issue_date': now.toIso8601String().split('T').first,
        'validity_date': now
            .add(const Duration(days: 30))
            .toIso8601String()
            .split('T')
            .first,
        'subtotal': source.subtotal,
        'total_tax': source.totalTax,
        'total_discount': source.totalDiscount,
        'total_amount': source.totalAmount,
        'global_discount_percent': source.globalDiscountPercent,
        'global_discount_amount': source.globalDiscountAmount,
        'notes': source.notes,
        'terms': source.terms,
      });

      // Duplicate line items
      final items = source.items;
      if (items.isNotEmpty) {
        final itemsData = items.asMap().entries.map((entry) {
          final item = entry.value;
          return {
            'quote_id': newId,
            'catalog_item_id': item.catalogItemId,
            'description': item.description,
            'quantity': item.quantity,
            'unit': item.unit,
            'unit_price': item.unitPrice,
            'tax_rate': item.taxRate,
            'discount_percent': item.discountPercent,
            'discount_amount': item.discountAmount,
            'line_total': item.lineTotal,
            'sort_order': entry.key,
          };
        }).toList();

        await _supabase
            .from(SupabaseConstants.quoteItemsTable)
            .insert(itemsData);
      }

      await loadQuotes();
      return newId;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'dupliquer le devis'),
      );
      return null;
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String? status) {
    if (status == state.statusFilter) {
      state = state.copyWith(clearFilter: true);
    } else {
      state = state.copyWith(statusFilter: status);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Quote? getQuoteById(String id) {
    try {
      return state.quotes.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Quote Form
// ══════════════════════════════════════════════════════════════════════════════

class QuoteFormState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? clientId;
  final DateTime issueDate;
  final DateTime validityDate;
  final List<EditableLineItem> lineItems;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final String? notes;
  final String? terms;
  final DocumentTotals totals;

  const QuoteFormState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.clientId,
    required this.issueDate,
    required this.validityDate,
    this.lineItems = const [],
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.notes,
    this.terms,
    this.totals = const DocumentTotals(
      subtotal: 0,
      totalTax: 0,
      totalDiscount: 0,
      globalDiscountAmount: 0,
      grandTotal: 0,
      depositAmount: 0,
      amountPaid: 0,
      amountDue: 0,
      taxBreakdown: {},
    ),
  });

  QuoteFormState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? clientId,
    DateTime? issueDate,
    DateTime? validityDate,
    List<EditableLineItem>? lineItems,
    double? globalDiscountPercent,
    double? globalDiscountAmount,
    String? notes,
    String? terms,
    DocumentTotals? totals,
    bool clearError = false,
    bool clearClient = false,
  }) {
    return QuoteFormState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      clientId: clearClient ? null : (clientId ?? this.clientId),
      issueDate: issueDate ?? this.issueDate,
      validityDate: validityDate ?? this.validityDate,
      lineItems: lineItems ?? this.lineItems,
      globalDiscountPercent:
          globalDiscountPercent ?? this.globalDiscountPercent,
      globalDiscountAmount:
          globalDiscountAmount ?? this.globalDiscountAmount,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      totals: totals ?? this.totals,
    );
  }
}

class QuoteFormNotifier extends StateNotifier<QuoteFormState> {
  QuoteFormNotifier({this.quoteId})
      : super(QuoteFormState(
          issueDate: DateTime.now(),
          validityDate: DateTime.now().add(const Duration(days: 30)),
          lineItems: quoteId != null ? [] : [EditableLineItem()],
          isLoading: quoteId != null,
        )) {
    if (quoteId != null) {
      _loadExistingQuote();
    }
  }

  final String? quoteId;
  static final _supabase = Supabase.instance.client;
  static const _uuid = Uuid();

  bool get isEditing => quoteId != null;

  Future<void> _loadExistingQuote() async {
    state = state.copyWith(isLoading: true);
    try {
      // Dispose old line items to avoid controller leaks
      for (final item in state.lineItems) {
        item.dispose();
      }

      final response = await _supabase
          .from(SupabaseConstants.quotesTable)
          .select('*, clients(*), quote_items(*)')
          .eq('id', quoteId!)
          .single();

      final quote = Quote.fromJson(response);
      final items = quote.items.map((item) {
        return EditableLineItem(
          catalogItemId: item.catalogItemId,
          description: item.description,
          quantity: item.quantity,
          unit: item.unit,
          unitPrice: item.unitPrice,
          taxRate: item.taxRate,
          discountPercent: item.discountPercent,
        );
      }).toList();

      state = QuoteFormState(
        isLoading: false,
        clientId: quote.clientId,
        issueDate: quote.issueDate,
        validityDate: quote.validityDate ?? DateTime.now().add(const Duration(days: 30)),
        lineItems: items.isEmpty ? [EditableLineItem()] : items,
        globalDiscountPercent: quote.globalDiscountPercent,
        globalDiscountAmount: quote.globalDiscountAmount,
        notes: quote.notes,
        terms: quote.terms,
      );
      recalculateTotals();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger le devis'),
      );
    }
  }

  void setClientId(String? clientId) {
    if (clientId == null) {
      state = state.copyWith(clearClient: true);
    } else {
      state = state.copyWith(clientId: clientId);
    }
  }

  void setIssueDate(DateTime date) {
    state = state.copyWith(issueDate: date);
  }

  void setValidityDate(DateTime date) {
    state = state.copyWith(validityDate: date);
  }

  void setNotes(String? notes) {
    state = state.copyWith(notes: notes);
  }

  void setTerms(String? terms) {
    state = state.copyWith(terms: terms);
  }

  void setGlobalDiscountPercent(double percent) {
    state = state.copyWith(globalDiscountPercent: percent);
    recalculateTotals();
  }

  void setGlobalDiscountAmount(double amount) {
    state = state.copyWith(globalDiscountAmount: amount);
    recalculateTotals();
  }

  void updateLineItems(List<EditableLineItem> items) {
    state = state.copyWith(lineItems: items);
    recalculateTotals();
  }

  void applyCatalogItem(int index, CatalogItem catalogItem) {
    if (index < 0 || index >= state.lineItems.length) return;
    final item = state.lineItems[index];
    item.catalogItemId = catalogItem.id;
    item.description = catalogItem.description ?? catalogItem.name;
    item.unitPrice = catalogItem.unitPrice;
    item.taxRate = catalogItem.defaultTaxRate ?? 19.25;
    item.unit = catalogItem.unit;

    item.descriptionController.text = item.description;
    item.unitPriceController.text = item.unitPrice.toString();
    item.taxRateController.text = item.taxRate.toString();

    state = state.copyWith(lineItems: [...state.lineItems]);
    recalculateTotals();
  }

  void recalculateTotals() {
    final lines = state.lineItems.map((item) {
      return LineInput(
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        taxRate: item.taxRate,
        discountPercent: item.discountPercent,
      );
    }).toList();

    final totals = CalculationUtils.calculateDocumentTotals(
      lines: lines,
      globalDiscountPercent: state.globalDiscountPercent,
      globalDiscountAmount: state.globalDiscountAmount,
    );

    state = state.copyWith(totals: totals);
  }

  Future<String?> save({bool asDraft = true}) async {
    if (state.clientId == null || state.clientId!.isEmpty) {
      state = state.copyWith(error: 'Veuillez selectionner un client.');
      return null;
    }

    // Sync controllers to properties before saving
    for (final item in state.lineItems) {
      item.description = item.descriptionController.text;
      item.quantity = double.tryParse(
              item.quantityController.text.replaceAll(',', '.')) ??
          item.quantity;
      item.unitPrice = double.tryParse(
              item.unitPriceController.text.replaceAll(',', '.')) ??
          item.unitPrice;
      item.taxRate = double.tryParse(
              item.taxRateController.text.replaceAll(',', '.')) ??
          item.taxRate;
      item.discountPercent = double.tryParse(
              item.discountController.text.replaceAll(',', '.')) ??
          item.discountPercent;
    }

    final validLines = state.lineItems
        .where((item) => item.description.trim().isNotEmpty)
        .toList();

    if (validLines.isEmpty) {
      state = state.copyWith(
          error: 'Veuillez ajouter au moins une ligne.');
      return null;
    }

    state = state.copyWith(isSaving: true, clearError: true);

    try {
      final now = DateTime.now();
      final status = asDraft ? 'draft' : 'sent';
      final totals = state.totals;

      if (isEditing) {
        await _supabase.from(SupabaseConstants.quotesTable).update({
          'client_id': state.clientId,
          'status': status,
          'issue_date': state.issueDate.toIso8601String().split('T').first,
          'validity_date':
              state.validityDate.toIso8601String().split('T').first,
          'subtotal': totals.subtotal,
          'total_tax': totals.totalTax,
          'total_discount': totals.totalDiscount,
          'total_amount': totals.grandTotal,
          'global_discount_percent': state.globalDiscountPercent,
          'global_discount_amount': state.globalDiscountAmount,
          'notes': state.notes,
          'terms': state.terms,
          'updated_at': now.toIso8601String(),
        }).eq('id', quoteId!);

        // Delete existing items and re-insert
        await _supabase
            .from(SupabaseConstants.quoteLinesTable)
            .delete()
            .eq('quote_id', quoteId!);

        final itemsData = _buildLineItemsData(validLines, quoteId!);
        if (itemsData.isNotEmpty) {
          await _supabase
              .from(SupabaseConstants.quoteLinesTable)
              .insert(itemsData);
        }

        state = state.copyWith(isSaving: false);
        return quoteId;
      } else {
        final newId = _uuid.v4();
        final userId = _supabase.auth.currentUser?.id;

        // Get company_id from profile
        final profileResp = await _supabase
            .from('profiles')
            .select('company_id')
            .eq('id', userId!)
            .single();
        final companyId = profileResp['company_id'] as String;

        // Generate quote number
        String quoteNumber;
        try {
          final result = await _supabase.rpc(
            SupabaseConstants.rpcGenerateQuoteNumber,
            params: {'p_company_id': companyId},
          );
          quoteNumber = result as String;
        } catch (_) {
          quoteNumber = 'DEV-${now.millisecondsSinceEpoch}';
        }

        await _supabase.from(SupabaseConstants.quotesTable).insert({
          'id': newId,
          'company_id': companyId,
          'client_id': state.clientId,
          'quote_number': quoteNumber,
          'status': status,
          'issue_date': state.issueDate.toIso8601String().split('T').first,
          'validity_date':
              state.validityDate.toIso8601String().split('T').first,
          'subtotal': totals.subtotal,
          'total_tax': totals.totalTax,
          'total_discount': totals.totalDiscount,
          'total_amount': totals.grandTotal,
          'global_discount_percent': state.globalDiscountPercent,
          'global_discount_amount': state.globalDiscountAmount,
          'notes': state.notes,
          'terms': state.terms,
          'created_by': userId,
        });

        final itemsData = _buildLineItemsData(validLines, newId);
        if (itemsData.isNotEmpty) {
          await _supabase
              .from(SupabaseConstants.quoteLinesTable)
              .insert(itemsData);
        }

        state = state.copyWith(isSaving: false);
        return newId;
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: friendlyError(e, 'sauvegarder le devis'),
      );
      return null;
    }
  }

  List<Map<String, dynamic>> _buildLineItemsData(
    List<EditableLineItem> lines,
    String parentId,
  ) {
    return lines.asMap().entries.map((entry) {
      final item = entry.value;
      final lineTotals = item.totals;
      return {
        'quote_id': parentId,
        'catalog_item_id': item.catalogItemId,
        'description': item.description,
        'quantity': item.quantity,
        'unit': item.unit,
        'unit_price': item.unitPrice,
        'tax_rate': item.taxRate,
        'discount_percent': item.discountPercent,
        'discount_amount': lineTotals.discountAmount,
        'line_total': lineTotals.totalAmount,
        'sort_order': entry.key,
      };
    }).toList();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    for (final item in state.lineItems) {
      item.dispose();
    }
    super.dispose();
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Providers
// ══════════════════════════════════════════════════════════════════════════════

final quotesListProvider =
    StateNotifierProvider<QuotesListNotifier, QuotesListState>((ref) {
  return QuotesListNotifier();
});

final quoteFormProvider = StateNotifierProvider.autoDispose
    .family<QuoteFormNotifier, QuoteFormState, String?>((ref, quoteId) {
  return QuoteFormNotifier(quoteId: quoteId);
});

/// Fetches a single quote with relations from Supabase.
final quoteDetailProvider =
    FutureProvider.family<Quote, String>((ref, quoteId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.quotesTable)
      .select('*, clients(*), quote_items(*)')
      .eq('id', quoteId)
      .single();
  return Quote.fromJson(response);
});

/// Provides the catalog items for the picker.
final catalogItemsProvider = FutureProvider<List<CatalogItem>>((ref) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.catalogItemsTable)
      .select()
      .eq('is_active', true)
      .order('name');
  return (response as List)
      .map((json) => CatalogItem.fromJson(json))
      .toList();
});
