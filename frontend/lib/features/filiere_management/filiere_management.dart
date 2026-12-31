class FiliereSummary {
  const FiliereSummary({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.classCount,
    required this.studentCount,
  });

  factory FiliereSummary.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] as Map<String, dynamic>? ?? const {};
    int readCount(String key) => (count[key] as num?)?.toInt() ?? 0;

    return FiliereSummary(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      classCount: readCount('classes'),
      studentCount: readCount('memberships'),
    );
  }

  final String id;
  final String name;
  final String code;
  final String status;
  final int classCount;
  final int studentCount;

  bool get isActive => status == 'ACTIVE';
}
