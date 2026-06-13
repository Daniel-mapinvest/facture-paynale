import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:facturier_pro/shared/models/business_document.dart';
import 'package:facturier_pro/shared/models/client.dart';
import 'package:facturier_pro/shared/models/company.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/quote.dart';

/// Service de generation de documents PDF (factures et devis).
class PdfService {
  pw.Font? _regularFont;
  pw.Font? _boldFont;

  Future<void> _loadFonts() async {
    if (_regularFont != null) return;
    _regularFont = await PdfGoogleFonts.notoSansRegular();
    _boldFont = await PdfGoogleFonts.notoSansBold();
  }

  pw.TextStyle _baseStyle({double fontSize = 10, bool bold = false, PdfColor? color}) {
    return pw.TextStyle(
      font: bold ? _boldFont : _regularFont,
      fontBold: _boldFont,
      fontSize: fontSize,
      color: color,
    );
  }
  // ---------------------------------------------------------------------------
  // Couleurs
  // ---------------------------------------------------------------------------
  static const _primaryColor = PdfColor.fromInt(0xFFB91C1C); // rouge Paynala fonce
  static const _accentColor = PdfColor.fromInt(0xFFDC2626);
  static const _lightBg = PdfColor.fromInt(0xFFF9FAFB);
  static const _borderColor = PdfColor.fromInt(0xFFD1D5DB);
  static const _headerBg = PdfColor.fromInt(0xFFB91C1C);
  static const _headerText = PdfColors.white;
  static const _altRowBg = PdfColor.fromInt(0xFFFEF2F2);
  static const _totalBg = PdfColor.fromInt(0xFFFEE2E2);
  static const _darkText = PdfColor.fromInt(0xFF171717);
  static const _mutedText = PdfColor.fromInt(0xFF6B7280);

  // ---------------------------------------------------------------------------
  // Methodes publiques
  // ---------------------------------------------------------------------------

  /// Genere un PDF de facture et retourne les octets du fichier.
  Future<Uint8List> generateInvoicePdf(
    Invoice invoice,
    Company company,
  ) async {
    await _loadFonts();
    final client = invoice.client;
    final items = invoice.items ?? [];

    final logoImage = await _fetchLogo(company.logoUrl);

    final pdf = pw.Document(
      author: company.name,
      title: 'Facture ${invoice.invoiceNumber}',
    );

    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      theme: pw.ThemeData.withFont(base: _regularFont!, bold: _boldFont!),
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        header: (context) => _buildHeader(
          company: company,
          logoImage: logoImage,
          documentTitle: 'FACTURE',
          documentNumber: invoice.invoiceNumber,
          issueDateLabel: "Date d'emission",
          issueDate: invoice.issueDate,
          secondDateLabel: "Date d'echeance",
          secondDate: invoice.dueDate,
          status: _invoiceStatusLabel(invoice.status),
        ),
        footer: (context) => _buildFooter(company, context),
        build: (context) => [
          pw.SizedBox(height: 8),
          _buildClientSection(client, isInvoice: true),
          pw.SizedBox(height: 20),
          _buildLineItemsTable(
            descriptions: items.map((e) => e.description).toList(),
            quantities: items.map((e) => e.quantity).toList(),
            units: items.map((e) => e.unit).toList(),
            unitPrices: items.map((e) => e.unitPrice).toList(),
            taxRates: items.map((e) => e.taxRate).toList(),
            discountPercents: items.map((e) => e.discountPercent).toList(),
            lineTotals: items.map((e) => e.lineTotal).toList(),
            currency: company.currency,
            taxLabel: company.taxName,
          ),
          pw.SizedBox(height: 12),
          _buildTotalsSection(
            subtotal: invoice.subtotal,
            taxAmount: invoice.totalTax,
            discountAmount: invoice.totalDiscount,
            totalAmount: invoice.totalAmount,
            amountPaid: invoice.amountPaid,
            amountDue: invoice.amountDue,
            currency: company.currency,
            isInvoice: true,
            taxLabel: company.taxName,
          ),
          if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            _buildNotesSection(invoice.notes!),
          ],
          if (invoice.terms != null &&
              invoice.terms!.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            _buildTermsSection(invoice.terms!),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  /// Genere un PDF de devis et retourne les octets du fichier.
  Future<Uint8List> generateQuotePdf(
    Quote quote,
    Company company,
  ) async {
    await _loadFonts();
    final client = quote.client;
    final items = quote.items ?? [];

    final logoImage = await _fetchLogo(company.logoUrl);

    final pdf = pw.Document(
      author: company.name,
      title: 'Devis ${quote.quoteNumber}',
    );

    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      theme: pw.ThemeData.withFont(base: _regularFont!, bold: _boldFont!),
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        header: (context) => _buildHeader(
          company: company,
          logoImage: logoImage,
          documentTitle: 'DEVIS',
          documentNumber: quote.quoteNumber,
          issueDateLabel: "Date d'emission",
          issueDate: quote.issueDate,
          secondDateLabel: 'Date de validite',
          secondDate: quote.validityDate,
          status: _quoteStatusLabel(quote.status),
        ),
        footer: (context) => _buildFooter(company, context),
        build: (context) => [
          pw.SizedBox(height: 8),
          _buildClientSection(client, isInvoice: false),
          pw.SizedBox(height: 20),
          _buildLineItemsTable(
            descriptions: items.map((e) => e.description).toList(),
            quantities: items.map((e) => e.quantity).toList(),
            units: items.map((e) => e.unit).toList(),
            unitPrices: items.map((e) => e.unitPrice).toList(),
            taxRates: items.map((e) => e.taxRate).toList(),
            discountPercents: items.map((e) => e.discountPercent).toList(),
            lineTotals: items.map((e) => e.lineTotal).toList(),
            currency: company.currency,
            taxLabel: company.taxName,
          ),
          pw.SizedBox(height: 12),
          _buildTotalsSection(
            subtotal: quote.subtotal,
            taxAmount: quote.totalTax,
            discountAmount: quote.totalDiscount,
            totalAmount: quote.totalAmount,
            currency: company.currency,
            isInvoice: false,
            taxLabel: company.taxName,
          ),
          if (quote.notes != null && quote.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            _buildNotesSection(quote.notes!),
          ],
          if (quote.terms != null &&
              quote.terms!.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            _buildTermsSection(quote.terms!),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  /// Génère un PDF de document secondaire (bon de livraison / bon de commande).
  Future<Uint8List> generateDocumentPdf(
    BusinessDocument doc,
    Company company,
  ) async {
    await _loadFonts();
    final client = doc.client;
    final items = doc.items;

    final logoImage = await _fetchLogo(company.logoUrl);

    final pdf = pw.Document(
      author: company.name,
      title: '${DocumentKind.label(doc.kind)} ${doc.documentNumber}',
    );

    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      theme: pw.ThemeData.withFont(base: _regularFont!, bold: _boldFont!),
    );

    final secondLabel = doc.kind == DocumentKind.deliveryNote
        ? 'Date de livraison'
        : 'Date souhaitée';

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        header: (context) => _buildHeader(
          company: company,
          logoImage: logoImage,
          documentTitle: DocumentKind.pdfTitle(doc.kind),
          documentNumber: doc.documentNumber,
          issueDateLabel: "Date d'emission",
          issueDate: doc.issueDate,
          secondDateLabel: secondLabel,
          secondDate: doc.dueDate,
          status: _documentStatusLabel(doc.status),
        ),
        footer: (context) => _buildFooter(company, context),
        build: (context) => [
          pw.SizedBox(height: 8),
          _buildClientSection(client, isInvoice: false),
          pw.SizedBox(height: 20),
          _buildLineItemsTable(
            descriptions: items.map((e) => e.description).toList(),
            quantities: items.map((e) => e.quantity).toList(),
            units: items.map((e) => e.unit).toList(),
            unitPrices: items.map((e) => e.unitPrice).toList(),
            taxRates: items.map((e) => e.taxRate).toList(),
            discountPercents: items.map((e) => e.discountPercent).toList(),
            lineTotals: items.map((e) => e.lineTotal).toList(),
            currency: company.currency,
            taxLabel: company.taxName,
          ),
          pw.SizedBox(height: 12),
          _buildTotalsSection(
            subtotal: doc.subtotal,
            taxAmount: doc.totalTax,
            discountAmount: doc.totalDiscount,
            totalAmount: doc.totalAmount,
            currency: company.currency,
            isInvoice: false,
            taxLabel: company.taxName,
          ),
          if (doc.notes != null && doc.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            _buildNotesSection(doc.notes!),
          ],
          if (doc.terms != null && doc.terms!.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            _buildTermsSection(doc.terms!),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  String _documentStatusLabel(String status) => switch (status) {
        'draft' => 'Brouillon',
        'sent' => 'Validé',
        'completed' => 'Terminé',
        'cancelled' => 'Annulé',
        _ => status,
      };

  // ---------------------------------------------------------------------------
  // En-tete du document
  // ---------------------------------------------------------------------------

  pw.Widget _buildHeader({
    required Company company,
    pw.MemoryImage? logoImage,
    required String documentTitle,
    required String documentNumber,
    required String issueDateLabel,
    required DateTime issueDate,
    required String secondDateLabel,
    DateTime? secondDate,
    required String status,
  }) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // --- Colonne gauche : logo + infos entreprise ---
            pw.Expanded(
              flex: 3,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      height: 60,
                      width: 60,
                      margin: const pw.EdgeInsets.only(bottom: 8),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  pw.Text(
                    company.name,
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  if (company.address != null && company.address!.isNotEmpty)
                    _infoText(company.address!),
                  if (company.city != null || company.country != null)
                    _infoText([company.city, company.country]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(', ')),
                  if (company.phone != null && company.phone!.isNotEmpty)
                    _infoText('Tel: ${company.phone}'),
                  if (company.email != null && company.email!.isNotEmpty)
                    _infoText(company.email!),
                  if (company.taxId != null && company.taxId!.isNotEmpty)
                    _infoText('NIF: ${company.taxId}'),
                  if (company.tradeRegister != null &&
                      company.tradeRegister!.isNotEmpty)
                    _infoText('RCCM: ${company.tradeRegister}'),
                ],
              ),
            ),

            // --- Colonne droite : titre + infos document ---
            pw.Expanded(
              flex: 2,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    padding:
                        const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: pw.BoxDecoration(
                      color: _primaryColor,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Text(
                      documentTitle,
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  _buildDocInfoBox(
                    number: documentNumber,
                    issueDateLabel: issueDateLabel,
                    issueDate: issueDate,
                    secondDateLabel: secondDateLabel,
                    secondDate: secondDate,
                    status: status,
                  ),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(color: _primaryColor, thickness: 2),
      ],
    );
  }

  /// Encadre contenant le numero, les dates et le statut du document.
  pw.Widget _buildDocInfoBox({
    required String number,
    required String issueDateLabel,
    required DateTime issueDate,
    required String secondDateLabel,
    DateTime? secondDate,
    required String status,
  }) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _borderColor, width: 0.8),
        borderRadius: pw.BorderRadius.circular(4),
        color: _lightBg,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _docInfoRow('Numero', number),
          pw.SizedBox(height: 3),
          _docInfoRow(issueDateLabel, dateFormat.format(issueDate)),
          pw.SizedBox(height: 3),
          _docInfoRow(secondDateLabel, secondDate != null ? dateFormat.format(secondDate) : '-'),
          pw.SizedBox(height: 3),
          _docInfoRow('Statut', status),
        ],
      ),
    );
  }

  pw.Widget _docInfoRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          '$label :',
          style: pw.TextStyle(fontSize: 8, color: _mutedText),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Section client
  // ---------------------------------------------------------------------------

  pw.Widget _buildClientSection(Client? client, {required bool isInvoice}) {
    final title = isInvoice ? 'Facturer a :' : 'Client :';
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _borderColor, width: 0.8),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 9,
                    color: _mutedText,
                  ),
                ),
                pw.SizedBox(height: 4),
                if (client != null) ...[
                  pw.Text(
                    client.name,
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: _darkText,
                    ),
                  ),
                  if (client.contactName != null &&
                      client.contactName!.isNotEmpty)
                    _infoText(client.contactName!),
                  if (client.address != null && client.address!.isNotEmpty)
                    _infoText(client.address!),
                  if (client.city != null || client.country != null)
                    _infoText([client.city, client.country]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(', ')),
                  if (client.phone != null && client.phone!.isNotEmpty)
                    _infoText('Tel: ${client.phone}'),
                  if (client.email != null && client.email!.isNotEmpty)
                    _infoText(client.email!),
                  if (client.taxId != null && client.taxId!.isNotEmpty)
                    _infoText('NIF: ${client.taxId}'),
                ] else
                  pw.Text(
                    'Client non defini',
                    style: const pw.TextStyle(fontSize: 10, color: _mutedText),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tableau des lignes
  // ---------------------------------------------------------------------------

  pw.Widget _buildLineItemsTable({
    required List<String> descriptions,
    required List<double> quantities,
    required List<String?> units,
    required List<double> unitPrices,
    required List<double> taxRates,
    required List<double> discountPercents,
    required List<double> lineTotals,
    required String currency,
    String taxLabel = 'Taxe',
  }) {
    final headers = ['Description', 'Qte', 'Prix unit.', taxLabel, 'Remise', 'Total HT'];
    final colWidths = <int, pw.TableColumnWidth>{
      0: const pw.FlexColumnWidth(3.5),
      1: const pw.FlexColumnWidth(1),
      2: const pw.FlexColumnWidth(1.5),
      3: const pw.FlexColumnWidth(1),
      4: const pw.FlexColumnWidth(1),
      5: const pw.FlexColumnWidth(1.5),
    };

    return pw.TableHelper.fromTextArray(
      border: pw.TableBorder.all(color: PdfColor.fromInt(0xFFE5E7EB), width: 0.5),
      headerDecoration: const pw.BoxDecoration(color: _headerBg),
      headerStyle: pw.TextStyle(
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: _headerText,
      ),
      headerAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.centerRight,
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.centerRight,
      },
      cellStyle: const pw.TextStyle(fontSize: 9, color: _darkText),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      headerPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      columnWidths: colWidths,
      oddRowDecoration: const pw.BoxDecoration(color: _altRowBg),
      headers: headers,
      data: List.generate(descriptions.length, (i) {
        final unitLabel = units[i] != null && units[i]!.isNotEmpty ? ' ${units[i]}' : '';
        final qtyStr = _formatQuantity(quantities[i]) + unitLabel;
        return [
          descriptions[i],
          qtyStr,
          _formatCurrency(unitPrices[i], currency),
          '${taxRates[i].toStringAsFixed(0)} %',
          discountPercents[i] > 0 ? '${discountPercents[i].toStringAsFixed(0)} %' : '-',
          _formatCurrency(lineTotals[i], currency),
        ];
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Section totaux
  // ---------------------------------------------------------------------------

  pw.Widget _buildTotalsSection({
    required double subtotal,
    required double taxAmount,
    required double discountAmount,
    required double totalAmount,
    double amountPaid = 0,
    double amountDue = 0,
    required String currency,
    required bool isInvoice,
    String taxLabel = 'taxes',
  }) {
    final rows = <_TotalRow>[
      _TotalRow('Sous-total HT', _formatCurrency(subtotal, currency)),
      _TotalRow('Total $taxLabel', _formatCurrency(taxAmount, currency)),
    ];

    if (discountAmount > 0) {
      rows.add(
        _TotalRow('Remise globale', '- ${_formatCurrency(discountAmount, currency)}'),
      );
    }

    rows.add(
      _TotalRow('Total TTC', _formatCurrency(totalAmount, currency), isBold: true, highlight: true),
    );

    if (isInvoice) {
      if (amountPaid > 0) {
        rows.add(
          _TotalRow('Montant paye', _formatCurrency(amountPaid, currency)),
        );
      }
      if (amountDue != totalAmount && amountPaid > 0) {
        rows.add(
          _TotalRow('Reste a payer', _formatCurrency(amountDue, currency), isBold: true, highlight: true),
        );
      }
    }

    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 260,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _borderColor, width: 0.8),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Column(
            children: rows.map((row) {
              return pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: row.highlight
                    ? const pw.BoxDecoration(color: _totalBg)
                    : null,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      row.label,
                      style: pw.TextStyle(
                        fontSize: row.isBold ? 11 : 9,
                        fontWeight:
                            row.isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                        color: _darkText,
                      ),
                    ),
                    pw.Text(
                      row.value,
                      style: pw.TextStyle(
                        fontSize: row.isBold ? 12 : 9,
                        fontWeight:
                            row.isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                        color: row.isBold ? _primaryColor : _darkText,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Notes & conditions
  // ---------------------------------------------------------------------------

  pw.Widget _buildNotesSection(String notes) {
    return _buildLabeledBlock('Notes', notes);
  }

  pw.Widget _buildTermsSection(String terms) {
    return _buildLabeledBlock('Conditions', terms);
  }

  pw.Widget _buildLabeledBlock(String title, String body) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: _lightBg,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _primaryColor,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            body,
            style: const pw.TextStyle(fontSize: 9, color: _darkText),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Instructions de paiement
  // ---------------------------------------------------------------------------

  pw.Widget _buildPaymentInstructions(Company company) {
    final hasBankInfo = (company.bankName != null && company.bankName!.isNotEmpty) ||
        (company.bankAccountNumber != null && company.bankAccountNumber!.isNotEmpty) ||
        (company.bankIban != null && company.bankIban!.isNotEmpty);

    final hasMomo = (company.mobileMoneyProvider != null &&
            company.mobileMoneyProvider!.isNotEmpty) ||
        (company.mobileMoneyNumber != null && company.mobileMoneyNumber!.isNotEmpty);

    final hasCustom = company.paymentInstructions != null &&
        company.paymentInstructions!.isNotEmpty;

    if (!hasBankInfo && !hasMomo && !hasCustom) return pw.SizedBox.shrink();

    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _accentColor, width: 0.8),
        borderRadius: pw.BorderRadius.circular(4),
        color: PdfColor.fromInt(0xFFFFFBFA),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Informations de paiement',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _primaryColor,
            ),
          ),
          pw.SizedBox(height: 6),

          if (hasBankInfo) ...[
            pw.Text(
              'Virement bancaire',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _darkText,
              ),
            ),
            pw.SizedBox(height: 2),
            if (company.bankName != null && company.bankName!.isNotEmpty)
              _paymentInfoRow('Banque', company.bankName!),
            if (company.bankAccountName != null &&
                company.bankAccountName!.isNotEmpty)
              _paymentInfoRow('Titulaire', company.bankAccountName!),
            if (company.bankAccountNumber != null &&
                company.bankAccountNumber!.isNotEmpty)
              _paymentInfoRow('N. de compte', company.bankAccountNumber!),
            if (company.bankIban != null && company.bankIban!.isNotEmpty)
              _paymentInfoRow('IBAN', company.bankIban!),
            pw.SizedBox(height: 6),
          ],

          if (hasMomo) ...[
            pw.Text(
              'Mobile Money',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _darkText,
              ),
            ),
            pw.SizedBox(height: 2),
            if (company.mobileMoneyProvider != null &&
                company.mobileMoneyProvider!.isNotEmpty)
              _paymentInfoRow('Operateur', company.mobileMoneyProvider!),
            if (company.mobileMoneyNumber != null &&
                company.mobileMoneyNumber!.isNotEmpty)
              _paymentInfoRow('Numero', company.mobileMoneyNumber!),
            pw.SizedBox(height: 6),
          ],

          if (hasCustom) ...[
            pw.Text(
              company.paymentInstructions!,
              style: const pw.TextStyle(fontSize: 9, color: _darkText),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _paymentInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 1),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 90,
            child: pw.Text(
              '$label :',
              style: const pw.TextStyle(fontSize: 8, color: _mutedText),
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pied de page
  // ---------------------------------------------------------------------------

  pw.Widget _buildFooter(Company company, pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: _primaryColor, thickness: 1),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              company.name,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            pw.Text(
              'Merci pour votre confiance',
              style: pw.TextStyle(
                fontSize: 8,
                fontStyle: pw.FontStyle.italic,
                color: _mutedText,
              ),
            ),
            pw.Text(
              'Page ${context.pageNumber} / ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: _mutedText),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Utilitaires
  // ---------------------------------------------------------------------------

  pw.Widget _infoText(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 1),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 9, color: _darkText),
      ),
    );
  }

  /// Tente de telecharger le logo de l'entreprise depuis une URL.
  /// Retourne `null` en cas d'echec.
  Future<pw.MemoryImage?> _fetchLogo(String? url) async {
    if (url == null || url.isEmpty) return null;
    try {
      final httpClient = HttpClient();
      httpClient.connectionTimeout = const Duration(seconds: 5);
      final request = await httpClient.getUrl(Uri.parse(url));
      final response = await request.close().timeout(
            const Duration(seconds: 5),
          );
      if (response.statusCode == 200) {
        final bytes = await response
            .fold<List<int>>([], (prev, chunk) => prev..addAll(chunk));
        if (bytes.isNotEmpty) {
          return pw.MemoryImage(Uint8List.fromList(bytes));
        }
      }
      httpClient.close();
    } catch (_) {
      // Silencieux : on n'affiche pas de logo si le telechargement echoue.
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Formatage des montants
  // ---------------------------------------------------------------------------

  /// Formate un montant selon la devise de l'entreprise.
  String _formatCurrency(double amount, String currency) {
    final cur = currency.toUpperCase();
    switch (cur) {
      case 'XAF':
      case 'XOF':
        return '${_formatNumber(amount, 0)} FCFA';
      case 'EUR':
        return '${_formatNumber(amount, 2)} \u20AC';
      case 'USD':
        return '\$ ${_formatNumber(amount, 2)}';
      default:
        return '${_formatNumber(amount, 2)} $cur';
    }
  }

  /// Formate un nombre avec separateur de milliers (espace) et le nombre de
  /// decimales indique.
  String _formatNumber(double value, int decimals) {
    final parts = value.toStringAsFixed(decimals).split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    final digits = intPart.replaceAll('-', '');
    final isNegative = value < 0;

    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }

    var result = buffer.toString();
    if (isNegative) result = '-$result';
    if (decimals > 0 && parts.length > 1) {
      result = '$result,${parts[1]}';
    }
    return result;
  }

  /// Formate une quantite : entier si pas de decimales, sinon 2 decimales.
  String _formatQuantity(double qty) {
    if (qty == qty.roundToDouble()) {
      return qty.toInt().toString();
    }
    return qty.toStringAsFixed(2);
  }

  // ---------------------------------------------------------------------------
  // Labels de statut
  // ---------------------------------------------------------------------------

  String _invoiceStatusLabel(String status) {
    switch (status) {
      case 'draft':
        return 'Brouillon';
      case 'sent':
        return 'Envoyee';
      case 'viewed':
        return 'Consultee';
      case 'partially_paid':
        return 'Partiellement payee';
      case 'paid':
        return 'Payee';
      case 'overdue':
        return 'En retard';
      case 'cancelled':
        return 'Annulee';
      default:
        return status;
    }
  }

  String _quoteStatusLabel(String status) {
    switch (status) {
      case 'draft':
        return 'Brouillon';
      case 'sent':
        return 'Envoye';
      case 'accepted':
        return 'Accepte';
      case 'rejected':
        return 'Refuse';
      case 'expired':
        return 'Expire';
      case 'converted':
        return 'Converti';
      default:
        return status;
    }
  }
}

/// Classe utilitaire interne pour les lignes du bloc totaux.
class _TotalRow {
  final String label;
  final String value;
  final bool isBold;
  final bool highlight;

  const _TotalRow(this.label, this.value, {this.isBold = false, this.highlight = false});
}
