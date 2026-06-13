class Client {
  final String id;
  final String companyId;
  final String clientType;
  final String name;
  final String? contactName;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? country;
  final String? taxId;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Client({
    required this.id,
    required this.companyId,
    this.clientType = 'individual',
    required this.name,
    this.contactName,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.taxId,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      clientType: json['client_type'] as String? ?? 'individual',
      name: json['name'] as String,
      contactName: json['contact_name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      taxId: json['tax_id'] as String?,
      notes: json['notes'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'client_type': clientType,
      'name': name,
      'contact_name': contactName,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'tax_id': taxId,
      'notes': notes,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Client copyWith({
    String? id,
    String? companyId,
    String? clientType,
    String? name,
    String? contactName,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? country,
    String? taxId,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Client(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      clientType: clientType ?? this.clientType,
      name: name ?? this.name,
      contactName: contactName ?? this.contactName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      taxId: taxId ?? this.taxId,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Client(id: $id, name: $name, clientType: $clientType, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Client &&
        other.id == id &&
        other.companyId == companyId &&
        other.clientType == clientType &&
        other.name == name &&
        other.contactName == contactName &&
        other.email == email &&
        other.phone == phone &&
        other.address == address &&
        other.city == city &&
        other.country == country &&
        other.taxId == taxId &&
        other.notes == notes &&
        other.isActive == isActive &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      companyId,
      clientType,
      name,
      contactName,
      email,
      phone,
      address,
      city,
      country,
      taxId,
      notes,
      isActive,
      createdAt,
      updatedAt,
    ]);
  }
}
