import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/user_management/user_management.dart';
import 'package:university_social/features/user_management/user_management_page.dart';
import 'package:university_social/features/user_management/user_management_repository.dart';

class _FakeUserRepository implements UserManagementRepository {
  final users = <ManagedUser>[
    const ManagedUser(
      id: 'user-1',
      email: 'sara@ehei.ma',
      firstName: 'Sara',
      lastName: 'Professor',
      role: 'PROFESSOR',
      status: 'ACTIVE',
      enrollmentCount: 0,
      classAdminCount: 2,
    ),
  ];

  @override
  Future<List<ManagedUser>> list({
    String? query,
    String? role,
    String? status,
  }) async {
    return users.where((user) {
      final matchesQuery =
          query == null ||
          query.isEmpty ||
          user.displayName.toLowerCase().contains(query.toLowerCase()) ||
          user.email.toLowerCase().contains(query.toLowerCase());
      final matchesRole = role == null || user.role == role;
      final matchesStatus = status == null || user.status == status;
      return matchesQuery && matchesRole && matchesStatus;
    }).toList();
  }

  @override
  Future<ManagedUser> updateStatus({
    required String id,
    required String status,
  }) async {
    final current = users.firstWhere((user) => user.id == id);
    final updated = ManagedUser(
      id: current.id,
      email: current.email,
      firstName: current.firstName,
      lastName: current.lastName,
      role: current.role,
      status: status,
      enrollmentCount: current.enrollmentCount,
      classAdminCount: current.classAdminCount,
    );
    users[users.indexOf(current)] = updated;
    return updated;
  }
}

void main() {
  testWidgets('searches and suspends a user', (tester) async {
    final repository = _FakeUserRepository();
    await tester.pumpWidget(
      MaterialApp(home: UserManagementPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sara Professor'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suspendre'));
    await tester.pumpAndSettle();

    expect(repository.users.single.status, 'SUSPENDED');
  });
}
