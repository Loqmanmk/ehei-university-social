class AdministrativeInvitation {
  const AdministrativeInvitation({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    required this.expiresAt,
    this.createdAt,
  });

  factory AdministrativeInvitation.fromJson(Map<String, dynamic> json) {
    return AdministrativeInvitation(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  final String id;
  final String email;
  final String role;
  final String status;
  final DateTime? expiresAt;
  final DateTime? createdAt;
}
