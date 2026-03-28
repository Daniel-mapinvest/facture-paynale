class Company {
  final String id;
  final String ownerId;
  final String name;
  final String? logoUrl;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String? country;
  final String currencyCode;
  final String? taxName;
  final double taxRate;
  final String invoicePrefix;
  final String quotePrefix;
  final int paymentTermsDays;
  final String? mobileMoneyDetails;
  final String? bankDetails;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Company({
    required this.id,
    required this.ownerId,
    required this.name,
    this.logoUrl,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.country,
    this.currencyCode = 'XAF',
    this.taxName,
    this.taxRate = 0,
    this.invoicePrefix = 'FAC',
    this.quotePrefix = 'DEV',
    this.paymentTermsDays = 7,
    this.mobileMoneyDetails,
    this.bankDetails,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      currencyCode: json['currency_code'] as String? ?? 'XAF',
      taxName: json['tax_name'] as String?,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      invoicePrefix: json['invoice_prefix'] as String? ?? 'FAC',
      quotePrefix: json['quote_prefix'] as String? ?? 'DEV',
      paymentTermsDays: json['payment_terms_days'] as int? ?? 7,
      mobileMoneyDetails: json['mobile_money_details'] as String?,
      bankDetails: json['bank_details'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'logo_url': logoUrl,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'country': country,
      'currency_code': currencyCode,
      'tax_name': taxName,
      'tax_rate': taxRate,
      'invoice_prefix': invoicePrefix,
      'quote_prefix': quotePrefix,
      'payment_terms_days': paymentTermsDays,
      'mobile_money_details': mobileMoneyDetails,
      'bank_details': bankDetails,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Company copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? logoUrl,
    String? phone,
    String? email,
    String? address,
    String? city,
    String? country,
    String? currencyCode,
    String? taxName,
    double? taxRate,
    String? invoicePrefix,
    String? quotePrefix,
    int? paymentTermsDays,
    String? mobileMoneyDetails,
    String? bankDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      currencyCode: currencyCode ?? this.currencyCode,
      taxName: taxName ?? this.taxName,
      taxRate: taxRate ?? this.taxRate,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      quotePrefix: quotePrefix ?? this.quotePrefix,
      paymentTermsDays: paymentTermsDays ?? this.paymentTermsDays,
      mobileMoneyDetails: mobileMoneyDetails ?? this.mobileMoneyDetails,
      bankDetails: bankDetails ?? this.bankDetails,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Company(id: $id, name: $name, email: $email, currencyCode: $currencyCode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Company &&
        other.id == id &&
        other.ownerId == ownerId &&
        other.name == name &&
        other.logoUrl == logoUrl &&
        other.phone == phone &&
        other.email == email &&
        other.address == address &&
        other.city == city &&
        other.country == country &&
        other.currencyCode == currencyCode &&
        other.taxName == taxName &&
        other.taxRate == taxRate &&
        other.invoicePrefix == invoicePrefix &&
        other.quotePrefix == quotePrefix &&
        other.paymentTermsDays == paymentTermsDays &&
        other.mobileMoneyDetails == mobileMoneyDetails &&
        other.bankDetails == bankDetails &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      ownerId,
      name,
      logoUrl,
      phone,
      email,
      address,
      city,
      country,
      currencyCode,
      taxName,
      taxRate,
      invoicePrefix,
      quotePrefix,
      paymentTermsDays,
      mobileMoneyDetails,
      bankDetails,
      createdAt,
      updatedAt,
    ]);
  }
}
