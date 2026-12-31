import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/filiere_management/filiere_management.dart';
import 'package:university_social/features/filiere_management/filiere_management_page.dart';
import 'package:university_social/features/filiere_management/filiere_management_repository.dart';

class _FakeFiliereRepository implements FiliereManagementRepository {
  final List<FiliereSummary> filieres = [
    const FiliereSummary(
      id: 'filiere-1',
      name: 'Développement',
      code: 'DEV',
      status: 'ACTIVE',
      classCount: 3,
      studentCount: 60,
    ),
  ];

  @override
  Future<List<FiliereSummary>> list() async => filieres;

  @override
  Future<FiliereSummary> create({
    required String name,
    required String code,
  }) async {
    final created = FiliereSummary(
      id: 'filiere-2',
      name: name,
      code: code.toUpperCase(),
      status: 'ACTIVE',
      classCount: 0,
      studentCount: 0,
    );
    filieres.add(created);
    return created;
  }

  @override
  Future<FiliereSummary> update({
    required String id,
    String? name,
    String? code,
    String? status,
  }) async {
    final current = filieres.firstWhere((item) => item.id == id);
    final updated = FiliereSummary(
      id: current.id,
      name: name ?? current.name,
      code: code?.toUpperCase() ?? current.code,
      status: status ?? current.status,
      classCount: current.classCount,
      studentCount: current.studentCount,
    );
    filieres[filieres.indexOf(current)] = updated;
    return updated;
  }
}

void main() {
  testWidgets('lists filieres and creates a new one', (tester) async {
    final repository = _FakeFiliereRepository();
    await tester.pumpWidget(
      MaterialApp(home: FiliereManagementPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Développement'), findsOneWidget);
    expect(find.textContaining('3 classes'), findsOneWidget);

    await tester.tap(find.text('Nouvelle filière'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom'),
      'Frontend',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Code'), 'FE');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Filière créée.'), findsOneWidget);
    expect(repository.filieres.any((item) => item.code == 'FE'), isTrue);
  });
}
