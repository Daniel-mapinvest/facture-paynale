import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/core/utils/calculation_utils.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/quote.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';
import 'package:facturier_pro/shared/widgets/line_items_editor.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Invoices List
// ══════════════════════════════════════════════════════════════════════════════

class InvoicesListState {
  final bool isLoading;
  final String? error;
  final List<Invoice> invoices;
  final String searchQuery;
  final String? statusFilter;

  const InvoicesListState({
    this.isLoading = false,
    this.error,
    this.invoices = const [],
    this.searchQuery = '',
    this.statusFilter,
  });

  List<Invoice> get filteredInvoices {
    var result = invoices;

    if (statusFilter != null) {
      result = result.where((i) => i.status == statusFilter).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((i) {
        return i.invoiceNumber.toLowerCase().contains(query) ||
            (i.client?.name.toLowerCase().contains(query) ?? false) ||
            (i.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }

  InvoicesListState copyWith({
    bool? isLoading,
    String? error,
    List<Invoice>? invoices,
    String? searchQuery,
    String? statusFilter,
    bool clearError = false,
    bool clearFilter = false,
  }) {
    return InvoicesListState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      invoices: invoices ?? this.invoices,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    );
  }
}

class InvoicesListNotifier extends StateNotifier<InvoicesListState> {
  InvoicesListNotifier() : super(const InvoicesListState()) {
    loadInvoices();
  }

  static final _supabase = Supabase.instance.client;

  Future<void> loadInvoices() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.invoicesTable)
          .select('*, clients(*), invoice_items(*), payments(*)')
          .order('created_at', ascending: false);

      final invoices =
          (response as List).map((json) => Invoice.fromJson(json)).toList();

      state = state.copyWith(isLoading: false, invoices: invoices);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les factures'),
      );
    }
  }

  Future<bool> updateStatus(String invoiceId, String newStatus) async {
    try {
      final updates = <String, dynamic>{
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (newStatus == 'sent') {
        updates['sent_at'] = DateTime.now().toIso8601String();
      } else if (newStatus == 'paid') {
        updates['paid_at'] = DateTime.now().toIso8601String();
      } else if (newStatus == 'cancelled') {
        updates['cancelled_at'] = DateTime.now().toIso8601String();
      }

      await _supabase
          .from(SupabaseConstants.invoicesTable)
          .update(updates)
          .eq('id', invoiceId);

      final invoices = state.invoices.map((i) {
        if (i.id == invoiceId) return i.copyWith(status: newStatus);
        return i;
      }).toList();

      state = state.copyWith(invoices: invoices);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'mettre à jour le statut'),
      );
      return false;
    }
  }

  Future<bool> deleteInvoice(String invoiceId) async {
    try {
      await _supabase
          .from(SupabaseConstants.invoicesTable)
          .delete()
          .eq('id', invoiceId);

      final invoices =
          state.invoices.where((i) => i.id != invoiceId).toList();
      state = state.copyWith(invoices: invoices);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'supprimer la facture'),
      );
      return false;
    }
  }

  /// Duplicates an invoice (creates a new draft with the same data and items).
  Future<String?> duplicateInvoice(Invoice source) async {
    try {
      final newId = const Uuid().v4();
      final now = DateTime.now();
      final companyId = source.companyId;

      // Generate a new invoice number
      String invoiceNumber;
      try {
        final result = await _supabase.rpc(
          SupabaseConstants.rpcGenerateInvoiceNumber,
          params: {'p_company_id': companyId},
        );
        invoiceNumber = result as String;
      } catch (_) {
        invoiceNumber = 'FAC-${now.millisecondsSinceEpoch}';
      }

      // Insert new invoice
      await _supabase.from(SupabaseConstants.invoicesTable).insert({
        'id': newId,
        'company_id': companyId,
        'client_id': source.clientId,
        'invoice_number': invoiceNumber,
        'status': 'draft',
        'issue_date': now.toIso8601String().split('T').first,
        'due_date': now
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
        'deposit_amount': 0,
        'amount_paid': 0,
        'amount_due': source.totalAmount,
        'notes': source.notes,
        'terms': source.terms,
        'payment_instructions': source.paymentInstructions,
      });

      // Duplicate line items
      final items = source.items;
      if (items.isNotEmpty) {
        final itemsData = items.asMap().entries.map((entry) {
          final item = entry.value;
          return {
            'invoice_id': newId,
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
            .from(SupabaseConstants.invoiceItemsTable)
            .insert(itemsData);
      }

      // Refresh the list
      await loadInvoices();
      return newId;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'dupliquer la facture'),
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

  Invoice? getInvoiceById(String id) {
    try {
      return state.invoices.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Invoice Form
// ══════════════════════════════════════════════════════════════════════════════

class InvoiceFormState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? clientId;
  final String? quoteId;
  final DateTime issueDate;
  final DateTime dueDate;
  final List<EditableLineItem> lineItems;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final double depositAmount;
  final String? notes;
  final String? terms;
  final String? paymentInstructions;
  final DocumentTotals totals;

  const InvoiceFormState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.clientId,
    this.quoteId,
    required this.issueDate,
    required this.dueDate,
    this.lineItems = const [],
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.depositAmount = 0,
    this.notes,
    this.terms,
    this.paymentInstructions,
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

  InvoiceFormState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? clientId,
    String? quoteId,
    DateTime? issueDate,
    DateTime? dueDate,
    List<EditableLineItem>? lineItems,
    double? globalDiscountPercent,
    double? globalDiscountAmount,
    double? depositAmount,
    String? notes,
    String? terms,
    String? paymentInstructions,
    DocumentTotals? totals,
    bool clearError = false,
    bool clearClient = false,
  }) {
    return InvoiceFormState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      clientId: clearClient ? null : (clientId ?? this.clientId),
      quoteId: quoteId ?? this.quoteId,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      lineItems: lineItems ?? this.lineItems,
      globalDiscountPercent:
          globalDiscountPercent ?? this.globalDiscountPercent,
      globalDiscountAmount:
          globalDiscountAmount ?? this.globalDiscountAmount,
      depositAmount: depositAmount ?? this.depositAmount,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      paymentInstructions:
          paymentInstructions ?? this.paymentInstructions,
      totals: totals ?? this.totals,
    );
  }
}

class InvoiceFormNotifier extends StateNotifier<InvoiceFormState> {
  InvoiceFormNotifier({this.invoiceId, this.fromQuoteId})
      : super(InvoiceFormState(
          issueDate: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 30)),
          lineItems: (invoiceId != null || fromQuoteId != null) ? [] : [EditableLineItem()],
          isLoading: invoiceId != null || fromQuoteId != null,
        )) {
    if (invoiceId != null) {
      _loadExistingInvoice();
    } else if (fromQuoteId != null) {
      _loadFromQuote();
    }
  }

  final String? invoiceId;
  final String? fromQuoteId;
  static final _supabase = Supabase.instance.client;
  static const _uuid = Uuid();

  bool get isEditing => invoiceId != null;

  Future<void> _loadExistingInvoice() async {
    state = state.copyWith(isLoading: true);
    try {
      for (final item in state.lineItems) {
        item.dispose();
      }

      final response = await _supabase
          .from(SupabaseConstants.invoicesTable)
          .select('*, clients(*), invoice_items(*), payments(*)')
          .eq('id', invoiceId!)
          .single();

      final invoice = Invoice.fromJson(response);
      final items = invoice.items.map((item) {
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

      state = InvoiceFormState(
        isLoading: false,
        clientId: invoice.clientId,
        quoteId: invoice.quoteId,
        issueDate: invoice.issueDate,
        dueDate: invoice.dueDate ?? DateTime.now().add(const Duration(days: 30)),
        lineItems: items.isEmpty ? [EditableLineItem()] : items,
        globalDiscountPercent: invoice.globalDiscountPercent,
        globalDiscountAmount: invoice.globalDiscountAmount,
        depositAmount: invoice.depositAmount,
        notes: invoice.notes,
        terms: invoice.terms,
        paymentInstructions: invoice.paymentInstructions,
      );
      recalculateTotals();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger la facture'),
      );
    }
  }

  Future<void> _loadFromQuote() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.quotesTable)
          .select('*, clients(*), quote_items(*)')
          .eq('id', fromQuoteId!)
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

      state = state.copyWith(
        isLoading: false,
        clientId: quote.clientId,
        quoteId: quote.id,
        issueDate: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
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
        error: friendlyError(e, 'charger le devis source'),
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

  void setDueDate(DateTime date) {
    state = state.copyWith(dueDate: date);
  }

  void setNotes(String? notes) {
    state = state.copyWith(notes: notes);
  }

  void setTerms(String? terms) {
    state = state.copyWith(terms: terms);
  }

  void setPaymentInstructions(String? instructions) {
    state = state.copyWith(paymentInstructions: instructions);
  }

  void setDepositAmount(double amount) {
    state = state.copyWith(depositAmount: amount);
    recalculateTotals();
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
      depositAmount: state.depositAmount,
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
        final updates = <String, dynamic>{
          'client_id': state.clientId,
          'status': status,
          'issue_date': state.issueDate.toIso8601String().split('T').first,
          'due_date': state.dueDate.toIso8601String().split('T').first,
          'subtotal': totals.subtotal,
          'total_tax': totals.totalTax,
          'total_discount': totals.totalDiscount,
          'total_amount': totals.grandTotal,
          'global_discount_percent': state.globalDiscountPercent,
          'global_discount_amount': state.globalDiscountAmount,
          'deposit_amount': state.depositAmount,
          'amount_due': totals.amountDue,
          'notes': state.notes,
          'terms': state.terms,
          'payment_instructions': state.paymentInstructions,
          'updated_at': now.toIso8601String(),
        };

        if (status == 'sent') {
          updates['sent_at'] = now.toIso8601String();
        }

        await _supabase
            .from(SupabaseConstants.invoicesTable)
            .update(updates)
            .eq('id', invoiceId!);

        // Delete existing items and re-insert
        await _supabase
            .from(SupabaseConstants.invoiceLinesTable)
            .delete()
            .eq('invoice_id', invoiceId!);

        final itemsData = _buildLineItemsData(validLines, invoiceId!);
        if (itemsData.isNotEmpty) {
          await _supabase
              .from(SupabaseConstants.invoiceLinesTable)
              .insert(itemsData);
        }

        state = state.copyWith(isSaving: false);
        return invoiceId;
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

        // Generate invoice number
        String invoiceNumber;
        try {
          final result = await _supabase.rpc(
            SupabaseConstants.rpcGenerateInvoiceNumber,
            params: {'p_company_id': companyId},
          );
          invoiceNumber = result as String;
        } catch (_) {
          invoiceNumber = 'FAC-${now.millisecondsSinceEpoch}';
        }

        final insertData = <String, dynamic>{
          'id': newId,
          'company_id': companyId,
          'client_id': state.clientId,
          'quote_id': state.quoteId,
          'invoice_number': invoiceNumber,
          'status': status,
          'issue_date': state.issueDate.toIso8601String().split('T').first,
          'due_date': state.dueDate.toIso8601String().split('T').first,
          'subtotal': totals.subtotal,
          'total_tax': totals.totalTax,
          'total_discount': totals.totalDiscount,
          'total_amount': totals.grandTotal,
          'global_discount_percent': state.globalDiscountPercent,
          'global_discount_amount': state.globalDiscountAmount,
          'deposit_amount': state.depositAmount,
          'amount_due': totals.amountDue,
          'notes': state.notes,
          'terms': state.terms,
          'payment_instructions': state.paymentInstructions,
          'created_by': userId,
        };

        if (status == 'sent') {
          insertData['sent_at'] = now.toIso8601String();
        }

        await _supabase
            .from(SupabaseConstants.invoicesTable)
            .insert(insertData);

        // If created from a quote, mark quote as converted
        if (state.quoteId != null) {
          await _supabase.from(SupabaseConstants.quotesTable).update({
            'status': 'converted',
            'converted_to_invoice_id': newId,
            'updated_at': now.toIso8601String(),
          }).eq('id', state.quoteId!);
        }

        final itemsData = _buildLineItemsData(validLines, newId);
        if (itemsData.isNotEmpty) {
          await _supabase
              .from(SupabaseConstants.invoiceLinesTable)
              .insert(itemsData);
        }

        state = state.copyWith(isSaving: false);
        return newId;
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: friendlyError(e, 'sauvegarder la facture'),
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
        'invoice_id': parentId,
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

final invoicesListProvider =
    StateNotifierProvider<InvoicesListNotifier, InvoicesListState>((ref) {
  return InvoicesListNotifier();
});

final invoiceFormProvider = StateNotifierProvider.autoDispose
    .family<InvoiceFormNotifier, InvoiceFormState, String?>((ref, invoiceId) {
  return InvoiceFormNotifier(invoiceId: invoiceId);
});

/// Provider for creating an invoice from a quote.
final invoiceFromQuoteFormProvider = StateNotifierProvider.autoDispose
    .family<InvoiceFormNotifier, InvoiceFormState, String>(
        (ref, fromQuoteId) {
  return InvoiceFormNotifier(fromQuoteId: fromQuoteId);
});

/// Fetches a single invoice with relations from Supabase.
final invoiceDetailProvider =
    FutureProvider.family<Invoice, String>((ref, invoiceId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.invoicesTable)
      .select('*, clients(*), invoice_items(*), payments(*)')
      .eq('id', invoiceId)
      .single();
  return Invoice.fromJson(response);
});
