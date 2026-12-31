import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/class_management/class_management.dart';
import 'package:university_social/features/class_management/class_management_page.dart';
import 'package:university_social/features/class_management/class_management_repository.dart';

class _FakeClassRepository implements ClassManagementRepository {
  final classes = <ManagedClass>[];

  @override
  Future<List<ManagedClass>> list() async => classes;

  @override
  Future<ClassManagementOptions> options() async =>
      const ClassManagementOptions(
        filieres: [
          ClassManagementFiliereOption(
            id: 'filiere-1',
            name: 'Dev',
            code: 'DEV',
          ),
        ],
        professors: [
          ClassManagementProfessorOption(
            id: 'professor-1',
            name: 'Sara Professor',
            email: 'sara@ehei.ma',
          ),
        ],
      );

  @override
  Future<ManagedClass> create({
    required String name,
    required String code,
    required String academicYear,
    required String filiereId,
    required String professorAdminId,
  }) async {
    final item = ManagedClass(
      id: 'class-1',
      name: name,
      code: code.toUpperCase(),
      academicYear: academicYear,
      status: 'ACTIVE',
      filiereId: filiereId,
      filiereName: 'Dev',
      professorAdminId: professorAdminId,
      professorName: 'Sara Professor',
      studentCount: 0,
    );
    classes.add(item);
    return item;
  }

  @override
  Future<ManagedClass> update({
    required String id,
    String? name,
    String? code,
    String? academicYear,
    String? filiereId,
    String? professorAdminId,
    String? status,
  }) async => classes.first;
}

void main() {
  testWidgets('creates a class with filiere and professor', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _FakeClassRepository();
    await tester.pumpWidget(
      MaterialApp(home: ClassManagementPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aucune classe pour le moment'), findsOneWidget);
    await tester.tap(find.text('Nouvelle classe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom'), 'DevOps');
    await tester.enterText(find.widgetWithText(TextFormField, 'Code'), 'DO');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Année académique'),
      '2025-2026',
    );
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.tap(dropdowns.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dev (DEV)').last);
    await tester.ensureVisible(dropdowns.last);
    await tester.pumpAndSettle();
    await tester.tap(dropdowns.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sara Professor').last);
    await tester.ensureVisible(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Classe créée.'), findsOneWidget);
    expect(repository.classes.single.code, 'DO');
  });
}
