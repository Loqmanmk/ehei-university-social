import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/main.dart';
import 'package:university_social/features/university_catalog/university_catalog.dart';
import 'package:university_social/features/university_catalog/university_catalog_repository.dart';

class _FakeCatalogRepository implements UniversityCatalogRepository {
  @override
  Future<List<UniversityFiliere>> listFilieres() async => const [];

  @override
  Future<List<UniversityClass>> listClasses() async => const [
    UniversityClass(
      id: 'class-1',
      name: 'DevOps',
      code: 'DEVOPS',
      academicYear: '2025-2026',
      filiereId: 'filiere-1',
      filiereName: 'Informatique',
      professorName: 'Professeur A',
    ),
  ];
}

void main() {
  testWidgets('affiche le tableau de bord universitaire', (tester) async {
    await tester.pumpWidget(
      UniversitySocialApp(
        signedIn: true,
        catalogRepository: _FakeCatalogRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, étudiant 👋'), findsOneWidget);
    expect(find.text('Mes classes'), findsNothing);

    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();

    expect(find.text('Mes classes'), findsOneWidget);
    expect(find.text('DevOps'), findsOneWidget);

    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(find.textContaining('DEFAULT_CONVERSATION_ID'), findsOneWidget);
  });

  testWidgets('sélectionne une classe depuis le catalogue', (tester) async {
    String? selectedClassId;
    await tester.pumpWidget(
      MaterialApp(
        home: ClassesPage(
          repository: _FakeCatalogRepository(),
          onClassSelected: (classId) => selectedClassId = classId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('DevOps'));
    expect(selectedClassId, 'class-1');
  });
}
