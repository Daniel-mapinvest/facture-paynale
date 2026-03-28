class Reminder {
  final String id;
  final String companyId;
  final String invoiceId;
  final String status;
  final String? message;
  final DateTime? sentAt;
  final DateTime createdAt;

  const Reminder({
    required this.id,
    required this.companyId,
    required this.invoiceId,
    this.status = 'pending',
    this.message,
    this.sentAt,
    required this.createdAt,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      invoiceId: json['invoice_id'] as String,
      status: json['status'] as String? ?? 'pending',
      message: json['message'] as String?,
      sentAt: json['sent_at'] != null
          ? DateTime.parse(json['sent_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'invoice_id': invoiceId,
      'status': status,
      'message': message,
      'sent_at': sentAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Reminder copyWith({
    String? id,
    String? companyId,
    String? invoiceId,
    String? status,
    String? message,
    DateTime? sentAt,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      invoiceId: invoiceId ?? this.invoiceId,
      status: status ?? this.status,
      message: message ?? this.message,
      sentAt: sentAt ?? this.sentAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Reminder(id: $id, invoiceId: $invoiceId, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Reminder &&
        other.id == id &&
        other.companyId == companyId &&
        other.invoiceId == invoiceId &&
        other.status == status &&
        other.message == message &&
        other.sentAt == sentAt &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      companyId,
      invoiceId,
      status,
      message,
      sentAt,
      createdAt,
    ]);
  }
}
