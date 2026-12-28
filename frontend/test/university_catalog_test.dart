import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/university_catalog/university_catalog.dart';

void main() {
  test('parses a filiere with its classes and professor metadata', () {
    final filiere = UniversityFiliere.fromJson({
      'id': 'filiere-1',
      'name': 'Génie logiciel',
      'code': 'GL',
      'status': 'ACTIVE',
      'classes': [
        {
          'id': 'class-1',
          'name': 'DevOps',
          'code': 'DEVOPS',
          'academicYear': '2025-2026',
        },
      ],
    });

    expect(filiere.name, 'Génie logiciel');
    expect(filiere.classes, hasLength(1));
    expect(filiere.classes.single.filiereId, 'filiere-1');
    expect(filiere.classes.single.name, 'DevOps');
  });

  test('formats a class professor name when both names exist', () {
    final universityClass = UniversityClass.fromJson({
      'id': 'class-1',
      'name': 'Frontend',
      'code': 'FRONT',
      'academicYear': '2025-2026',
      'filiereId': 'filiere-1',
      'filiere': {'name': 'Génie logiciel'},
      'professorAdmin': {'firstName': 'Sara', 'lastName': 'Amrani'},
    });

    expect(universityClass.filiereName, 'Génie logiciel');
    expect(universityClass.professorName, 'Sara Amrani');
  });
}
