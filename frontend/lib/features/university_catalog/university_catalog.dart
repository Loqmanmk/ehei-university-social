class UniversityClass {
  const UniversityClass({
    required this.id,
    required this.name,
    required this.code,
    required this.academicYear,
    required this.filiereId,
    this.filiereName,
    this.professorName,
  });

  factory UniversityClass.fromJson(Map<String, dynamic> json) {
    final filiere = json['filiere'] as Map<String, dynamic>?;
    final professor = json['professorAdmin'] as Map<String, dynamic>?;
    final firstName = professor?['firstName'] as String? ?? '';
    final lastName = professor?['lastName'] as String? ?? '';

    return UniversityClass(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      academicYear: json['academicYear'] as String,
      filiereId: json['filiereId'] as String,
      filiereName: filiere?['name'] as String?,
      professorName: '$firstName $lastName'.trim().isEmpty
          ? null
          : '$firstName $lastName'.trim(),
    );
  }

  final String id;
  final String name;
  final String code;
  final String academicYear;
  final String filiereId;
  final String? filiereName;
  final String? professorName;
}

class UniversityFiliere {
  const UniversityFiliere({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.classes,
  });

  factory UniversityFiliere.fromJson(Map<String, dynamic> json) {
    final classes = json['classes'] as List<dynamic>? ?? const [];
    return UniversityFiliere(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      status: json['status'] as String? ?? 'ACTIVE',
      classes: classes
          .map(
            (item) => UniversityClass.fromJson({
              ...item as Map<String, dynamic>,
              'filiereId': json['id'],
              'filiere': json,
            }),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final String name;
  final String code;
  final String status;
  final List<UniversityClass> classes;
}
