import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard_page.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard_repository.dart';

class _FakeAdminDashboardRepository implements AdminDashboardRepository {
  @override
  Future<AdminDashboard> load() async => const AdminDashboard(
    universityName: 'EHEI University',
    statistics: AdminDashboardStatistics(
      students: 120,
      professors: 18,
      administrators: 2,
      totalActiveUsers: 140,
      filieres: 6,
      classes: 24,
      pendingInvitations: 4,
    ),
    recentInvitations: [],
  );
}

void main() {
  testWidgets('renders administrator dashboard statistics', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboardPage(repository: _FakeAdminDashboardRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('EHEI University'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Étudiants'), findsOneWidget);
    expect(find.text('Filières actives'), findsOneWidget);
    expect(find.text('Aucune invitation récente'), findsOneWidget);
  });
}
