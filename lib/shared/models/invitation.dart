/// Invitation d'un collaborateur à rejoindre une entreprise.
///
/// Statuts : `pending` (en attente), `accepted` (compte rattaché),
/// `revoked` (annulée par le propriétaire).
class Invitation {
  final String id;
  final String companyId;
  final String email;
  final String role; // 'collaborator' | 'owner'
  final String status; // 'pending' | 'accepted' | 'revoked'
  final String? invitedBy;
  final DateTime createdAt;
  final DateTime? acceptedAt;

  const Invitation({
    required this.id,
    required this.companyId,
    required this.email,
    this.role = 'collaborator',
    this.status = 'pending',
    this.invitedBy,
    required this.createdAt,
    this.acceptedAt,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) {
    return Invitation(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'collaborator',
      status: json['status'] as String? ?? 'pending',
      invitedBy: json['invited_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      acceptedAt: json['accepted_at'] != null
          ? DateTime.parse(json['accepted_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'email': email,
      'role': role,
      'status': status,
      'invited_by': invitedBy,
      'created_at': createdAt.toIso8601String(),
      'accepted_at': acceptedAt?.toIso8601String(),
    };
  }
}
