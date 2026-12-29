class UniversityProfile {
  const UniversityProfile({
    required this.id,
    required this.name,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UniversityProfile.fromJson(Map<String, dynamic> json) {
    return UniversityProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  final String id;
  final String name;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
