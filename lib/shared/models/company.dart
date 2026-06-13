class Company {
  final String id;
  final String name;
  final String? logoUrl;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? country;
  final String currency;
  final String? language;
  final String? timezone;
  final String? activityType;
  final String? taxId;
  final String? tradeRegister;
  final double defaultTaxRate;
  final String taxName;
  final int defaultPaymentTerms;
  final String invoicePrefix;
  final String quotePrefix;
  final int invoiceNextNumber;
  final int quoteNextNumber;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? bankIban;
  final String? mobileMoneyNumber;
  final String? mobileMoneyProvider;
  final String? signatureUrl;
  final String? stampUrl;
  final String? paymentInstructions;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Company({
    required this.id,
    required this.name,
    this.logoUrl,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.currency = 'XAF',
    this.language,
    this.timezone,
    this.activityType,
    this.taxId,
    this.tradeRegister,
    this.defaultTaxRate = 0,
    this.taxName = 'TVA',
    this.defaultPaymentTerms = 7,
    this.invoicePrefix = 'FAC',
    this.quotePrefix = 'DEV',
    this.invoiceNextNumber = 1,
    this.quoteNextNumber = 1,
    this.bankName,
    this.bankAccountName,
    this.bankAccountNumber,
    this.bankIban,
    this.mobileMoneyNumber,
    this.mobileMoneyProvider,
    this.signatureUrl,
    this.stampUrl,
    this.paymentInstructions,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      currency: json['currency'] as String? ?? 'XAF',
      language: json['language'] as String?,
      timezone: json['timezone'] as String?,
      activityType: json['activity_type'] as String?,
      taxId: json['tax_id'] as String?,
      tradeRegister: json['trade_register'] as String?,
      defaultTaxRate: (json['default_tax_rate'] as num?)?.toDouble() ?? 0,
      taxName: json['tax_name'] as String? ?? 'TVA',
      defaultPaymentTerms: json['default_payment_terms'] as int? ?? 7,
      invoicePrefix: json['invoice_prefix'] as String? ?? 'FAC',
      quotePrefix: json['quote_prefix'] as String? ?? 'DEV',
      invoiceNextNumber: json['invoice_next_number'] as int? ?? 1,
      quoteNextNumber: json['quote_next_number'] as int? ?? 1,
      bankName: json['bank_name'] as String?,
      bankAccountName: json['bank_account_name'] as String?,
      bankAccountNumber: json['bank_account_number'] as String?,
      bankIban: json['bank_iban'] as String?,
      mobileMoneyNumber: json['mobile_money_number'] as String?,
      mobileMoneyProvider: json['mobile_money_provider'] as String?,
      signatureUrl: json['signature_url'] as String?,
      stampUrl: json['stamp_url'] as String?,
      paymentInstructions: json['payment_instructions'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo_url': logoUrl,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'currency': currency,
      'language': language,
      'timezone': timezone,
      'activity_type': activityType,
      'tax_id': taxId,
      'trade_register': tradeRegister,
      'default_tax_rate': defaultTaxRate,
      'tax_name': taxName,
      'default_payment_terms': defaultPaymentTerms,
      'invoice_prefix': invoicePrefix,
      'quote_prefix': quotePrefix,
      'invoice_next_number': invoiceNextNumber,
      'quote_next_number': quoteNextNumber,
      'bank_name': bankName,
      'bank_account_name': bankAccountName,
      'bank_account_number': bankAccountNumber,
      'bank_iban': bankIban,
      'mobile_money_number': mobileMoneyNumber,
      'mobile_money_provider': mobileMoneyProvider,
      'signature_url': signatureUrl,
      'stamp_url': stampUrl,
      'payment_instructions': paymentInstructions,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Company copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? country,
    String? currency,
    String? language,
    String? timezone,
    String? activityType,
    String? taxId,
    String? tradeRegister,
    double? defaultTaxRate,
    String? taxName,
    int? defaultPaymentTerms,
    String? invoicePrefix,
    String? quotePrefix,
    int? invoiceNextNumber,
    int? quoteNextNumber,
    String? bankName,
    String? bankAccountName,
    String? bankAccountNumber,
    String? bankIban,
    String? mobileMoneyNumber,
    String? mobileMoneyProvider,
    String? signatureUrl,
    String? stampUrl,
    String? paymentInstructions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      activityType: activityType ?? this.activityType,
      taxId: taxId ?? this.taxId,
      tradeRegister: tradeRegister ?? this.tradeRegister,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      taxName: taxName ?? this.taxName,
      defaultPaymentTerms: defaultPaymentTerms ?? this.defaultPaymentTerms,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      quotePrefix: quotePrefix ?? this.quotePrefix,
      invoiceNextNumber: invoiceNextNumber ?? this.invoiceNextNumber,
      quoteNextNumber: quoteNextNumber ?? this.quoteNextNumber,
      bankName: bankName ?? this.bankName,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankIban: bankIban ?? this.bankIban,
      mobileMoneyNumber: mobileMoneyNumber ?? this.mobileMoneyNumber,
      mobileMoneyProvider: mobileMoneyProvider ?? this.mobileMoneyProvider,
      signatureUrl: signatureUrl ?? this.signatureUrl,
      stampUrl: stampUrl ?? this.stampUrl,
      paymentInstructions: paymentInstructions ?? this.paymentInstructions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Company(id: $id, name: $name, email: $email, currency: $currency)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Company &&
        other.id == id &&
        other.name == name &&
        other.logoUrl == logoUrl &&
        other.email == email &&
        other.phone == phone &&
        other.address == address &&
        other.city == city &&
        other.country == country &&
        other.currency == currency &&
        other.language == language &&
        other.timezone == timezone &&
        other.activityType == activityType &&
        other.taxId == taxId &&
        other.tradeRegister == tradeRegister &&
        other.defaultTaxRate == defaultTaxRate &&
        other.taxName == taxName &&
        other.defaultPaymentTerms == defaultPaymentTerms &&
        other.invoicePrefix == invoicePrefix &&
        other.quotePrefix == quotePrefix &&
        other.invoiceNextNumber == invoiceNextNumber &&
        other.quoteNextNumber == quoteNextNumber &&
        other.bankName == bankName &&
        other.bankAccountName == bankAccountName &&
        other.bankAccountNumber == bankAccountNumber &&
        other.bankIban == bankIban &&
        other.mobileMoneyNumber == mobileMoneyNumber &&
        other.mobileMoneyProvider == mobileMoneyProvider &&
        other.signatureUrl == signatureUrl &&
        other.stampUrl == stampUrl &&
        other.paymentInstructions == paymentInstructions &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      name,
      logoUrl,
      email,
      phone,
      address,
      city,
      country,
      currency,
      language,
      timezone,
      activityType,
      taxId,
      tradeRegister,
      defaultTaxRate,
      taxName,
      defaultPaymentTerms,
      invoicePrefix,
      quotePrefix,
      invoiceNextNumber,
      quoteNextNumber,
      bankName,
      bankAccountName,
      bankAccountNumber,
      bankIban,
      mobileMoneyNumber,
      mobileMoneyProvider,
      signatureUrl,
      stampUrl,
      paymentInstructions,
      createdAt,
      updatedAt,
    ]);
  }
}
