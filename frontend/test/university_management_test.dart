import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/university_management/university_management.dart';
import 'package:university_social/features/university_management/university_management_page.dart';
import 'package:university_social/features/university_management/university_management_repository.dart';

class _FakeUniversityRepository implements UniversityManagementRepository {
  String name = 'EHEI University';

  @override
  Future<UniversityProfile> load() async =>
      UniversityProfile(id: 'university-1', name: name, status: 'ACTIVE');

  @override
  Future<UniversityProfile> updateName(String updatedName) async {
    name = updatedName;
    return UniversityProfile(id: 'university-1', name: name, status: 'ACTIVE');
  }
}

void main() {
  testWidgets('loads and updates university information', (tester) async {
    final repository = _FakeUniversityRepository();
    await tester.pumpWidget(
      MaterialApp(home: UniversityManagementPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gestion de l’université'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'EHEI Connect');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(repository.name, 'EHEI Connect');
    expect(find.text('Nom de l’université mis à jour.'), findsOneWidget);
  });
}
