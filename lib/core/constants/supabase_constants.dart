/// Supabase table names and related constants.
library;

class SupabaseConstants {
  SupabaseConstants._();

  // ── Auth ───────────────────────────────────────────────────────────────
  static const String profilesTable = 'profiles';

  // ── Business ──────────────────────────────────────────────────────────
  static const String businessesTable = 'businesses';
  static const String businessSettingsTable = 'business_settings';

  // ── Clients ───────────────────────────────────────────────────────────
  static const String clientsTable = 'clients';
  static const String clientAddressesTable = 'client_addresses';
  static const String clientContactsTable = 'client_contacts';

  // ── Catalogue ─────────────────────────────────────────────────────────
  static const String categoriesTable = 'categories';
  static const String productsTable = 'products';
  static const String servicesTable = 'services';
  static const String catalogItemsTable = 'catalog_items';

  // ── Documents ─────────────────────────────────────────────────────────
  static const String invoicesTable = 'invoices';
  static const String invoiceLinesTable = 'invoice_lines';
  static const String quotesTable = 'quotes';
  static const String quoteLinesTable = 'quote_lines';
  static const String creditNotesTable = 'credit_notes';
  static const String creditNoteLinesTable = 'credit_note_lines';
  static const String deliveryNotesTable = 'delivery_notes';
  static const String deliveryNoteLinesTable = 'delivery_note_lines';
  static const String purchaseOrdersTable = 'purchase_orders';
  static const String purchaseOrderLinesTable = 'purchase_order_lines';

  // ── Payments ──────────────────────────────────────────────────────────
  static const String paymentsTable = 'payments';
  static const String paymentMethodsTable = 'payment_methods';

  // ── Numbering ─────────────────────────────────────────────────────────
  static const String numberSequencesTable = 'number_sequences';

  // ── Attachments ───────────────────────────────────────────────────────
  static const String attachmentsTable = 'attachments';

  // ── Activity / Audit ──────────────────────────────────────────────────
  static const String activityLogsTable = 'activity_logs';

  // ── Storage Buckets ───────────────────────────────────────────────────
  static const String logosBucket = 'logos';
  static const String attachmentsBucket = 'attachments';
  static const String exportsBucket = 'exports';
  static const String signaturesBucket = 'signatures';

  // ── RPC Functions ─────────────────────────────────────────────────────
  static const String rpcNextInvoiceNumber = 'next_invoice_number';
  static const String rpcNextQuoteNumber = 'next_quote_number';
  static const String rpcDashboardStats = 'get_dashboard_stats';
  static const String rpcRevenueByMonth = 'get_revenue_by_month';
  static const String rpcOutstandingInvoices = 'get_outstanding_invoices';
  static const String rpcClientBalance = 'get_client_balance';
}
