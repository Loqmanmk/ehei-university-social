class ManagedClass {
  const ManagedClass({
    required this.id,
    required this.name,
    required this.code,
    required this.academicYear,
    required this.status,
    required this.filiereId,
    required this.filiereName,
    required this.professorAdminId,
    required this.professorName,
    required this.studentCount,
  });

  factory ManagedClass.fromJson(Map<String, dynamic> json) {
    final filiere = json['filiere'] as Map<String, dynamic>? ?? const {};
    final professor =
        json['professorAdmin'] as Map<String, dynamic>? ?? const {};
    final count = json['_count'] as Map<String, dynamic>? ?? const {};
    final firstName = professor['firstName'] as String? ?? '';
    final lastName = professor['lastName'] as String? ?? '';

    return ManagedClass(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      filiereId: json['filiereId'] as String? ?? filiere['id'] as String? ?? '',
      filiereName: filiere['name'] as String? ?? '',
      professorAdminId:
          json['professorAdminId'] as String? ??
          professor['id'] as String? ??
          '',
      professorName: [
        firstName,
        lastName,
      ].where((part) => part.isNotEmpty).join(' '),
      studentCount: (count['enrollments'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String name;
  final String code;
  final String academicYear;
  final String status;
  final String filiereId;
  final String filiereName;
  final String professorAdminId;
  final String professorName;
  final int studentCount;

  bool get isActive => status == 'ACTIVE';
}

class ClassManagementFiliereOption {
  const ClassManagementFiliereOption({
    required this.id,
    required this.name,
    required this.code,
  });

  factory ClassManagementFiliereOption.fromJson(Map<String, dynamic> json) {
    return ClassManagementFiliereOption(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
    );
  }

  final String id;
  final String name;
  final String code;
}

class ClassManagementProfessorOption {
  const ClassManagementProfessorOption({
    required this.id,
    required this.name,
    required this.email,
  });

  factory ClassManagementProfessorOption.fromJson(Map<String, dynamic> json) {
    final firstName = json['firstName'] as String? ?? '';
    final lastName = json['lastName'] as String? ?? '';
    return ClassManagementProfessorOption(
      id: json['id'] as String? ?? '',
      name: [firstName, lastName].where((part) => part.isNotEmpty).join(' '),
      email: json['email'] as String? ?? '',
    );
  }

  final String id;
  final String name;
  final String email;
}

class ClassManagementOptions {
  const ClassManagementOptions({
    required this.filieres,
    required this.professors,
  });

  factory ClassManagementOptions.fromJson(Map<String, dynamic> json) {
    return ClassManagementOptions(
      filieres: (json['filieres'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ClassManagementFiliereOption.fromJson)
          .toList(growable: false),
      professors: (json['professors'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ClassManagementProfessorOption.fromJson)
          .toList(growable: false),
    );
  }

  final List<ClassManagementFiliereOption> filieres;
  final List<ClassManagementProfessorOption> professors;
}
