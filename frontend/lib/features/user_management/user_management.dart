class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.status,
    required this.enrollmentCount,
    required this.classAdminCount,
  });

  factory ManagedUser.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] as Map<String, dynamic>? ?? const {};
    return ManagedUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      enrollmentCount: (count['enrollments'] as num?)?.toInt() ?? 0,
      classAdminCount: (count['administeredClasses'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String status;
  final int enrollmentCount;
  final int classAdminCount;

  String get displayName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? email : name;
  }
}
