/// Supabase table names and related constants.
library;

class SupabaseConstants {
  SupabaseConstants._();

  // ── Auth ───────────────────────────────────────────────────────────────
  static const String profilesTable = 'profiles';

  // ── Business ──────────────────────────────────────────────────────────
  static const String companiesTable = 'companies';
  static const String businessesTable = 'companies'; // alias

  // ── Clients ───────────────────────────────────────────────────────────
  static const String clientsTable = 'clients';

  // ── Catalogue ─────────────────────────────────────────────────────────
  static const String catalogItemsTable = 'catalog_items';

  // ── Documents ─────────────────────────────────────────────────────────
  static const String invoicesTable = 'invoices';
  static const String invoiceItemsTable = 'invoice_items';
  static const String invoiceLinesTable = 'invoice_items'; // alias
  static const String quotesTable = 'quotes';
  static const String quoteItemsTable = 'quote_items';
  static const String quoteLinesTable = 'quote_items'; // alias

  // ── Payments ──────────────────────────────────────────────────────────
  static const String paymentsTable = 'payments';

  // ── Reminders ─────────────────────────────────────────────────────────
  static const String remindersTable = 'reminders';

  // ── Audit ─────────────────────────────────────────────────────────────
  static const String auditLogsTable = 'audit_logs';
  static const String activityLogsTable = 'audit_logs'; // alias

  // ── Storage Buckets ───────────────────────────────────────────────────
  static const String companyAssetsBucket = 'company-assets';

  // ── RPC Functions ─────────────────────────────────────────────────────
  static const String rpcGenerateInvoiceNumber = 'generate_invoice_number';
  static const String rpcGenerateQuoteNumber = 'generate_quote_number';
}
