class Client {
  final String id;
  final String companyId;
  final String name;
  final String type;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? country;
  final String? taxIdentifier;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Client({
    required this.id,
    required this.companyId,
    required this.name,
    this.type = 'individual',
    this.email,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.taxIdentifier,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      name: json['name'] as String,
      type: json['type'] as String? ?? 'individual',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      taxIdentifier: json['tax_identifier'] as String?,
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
      'name': name,
      'type': type,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'tax_identifier': taxIdentifier,
      'notes': notes,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Client copyWith({
    String? id,
    String? companyId,
    String? name,
    String? type,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? country,
    String? taxIdentifier,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Client(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      type: type ?? this.type,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      taxIdentifier: taxIdentifier ?? this.taxIdentifier,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Client(id: $id, name: $name, type: $type, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Client &&
        other.id == id &&
        other.companyId == companyId &&
        other.name == name &&
        other.type == type &&
        other.email == email &&
        other.phone == phone &&
        other.address == address &&
        other.city == city &&
        other.country == country &&
        other.taxIdentifier == taxIdentifier &&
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
      name,
      type,
      email,
      phone,
      address,
      city,
      country,
      taxIdentifier,
      notes,
      isActive,
      createdAt,
      updatedAt,
    ]);
  }
}
