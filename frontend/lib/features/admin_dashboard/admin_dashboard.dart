class AdminDashboard {
  const AdminDashboard({
    required this.universityName,
    required this.statistics,
    required this.recentInvitations,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    final university = json['university'] as Map<String, dynamic>? ?? const {};
    final statistics = json['statistics'] as Map<String, dynamic>? ?? const {};
    final invitations = json['recentInvitations'] as List<dynamic>? ?? const [];

    return AdminDashboard(
      universityName: university['name'] as String? ?? 'Université',
      statistics: AdminDashboardStatistics.fromJson(statistics),
      recentInvitations: invitations
          .whereType<Map<String, dynamic>>()
          .map(AdminInvitation.fromJson)
          .toList(growable: false),
    );
  }

  final String universityName;
  final AdminDashboardStatistics statistics;
  final List<AdminInvitation> recentInvitations;
}

class AdminDashboardStatistics {
  const AdminDashboardStatistics({
    required this.students,
    required this.professors,
    required this.administrators,
    required this.totalActiveUsers,
    required this.filieres,
    required this.classes,
    required this.pendingInvitations,
  });

  factory AdminDashboardStatistics.fromJson(Map<String, dynamic> json) {
    int readCount(String key) => (json[key] as num?)?.toInt() ?? 0;

    return AdminDashboardStatistics(
      students: readCount('students'),
      professors: readCount('professors'),
      administrators: readCount('administrators'),
      totalActiveUsers: readCount('totalActiveUsers'),
      filieres: readCount('filieres'),
      classes: readCount('classes'),
      pendingInvitations: readCount('pendingInvitations'),
    );
  }

  final int students;
  final int professors;
  final int administrators;
  final int totalActiveUsers;
  final int filieres;
  final int classes;
  final int pendingInvitations;
}

class AdminInvitation {
  const AdminInvitation({
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  factory AdminInvitation.fromJson(Map<String, dynamic> json) {
    return AdminInvitation(
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  final String email;
  final String role;
  final String status;
  final DateTime? createdAt;
}
