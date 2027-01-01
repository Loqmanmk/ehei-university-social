import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard_page.dart';
import 'package:university_social/features/admin_dashboard/admin_dashboard_repository.dart';
import 'package:university_social/features/filiere_management/filiere_management.dart';
import 'package:university_social/features/filiere_management/filiere_management_repository.dart';
import 'package:university_social/features/class_management/class_management.dart';
import 'package:university_social/features/class_management/class_management_repository.dart';
import 'package:university_social/features/user_management/user_management.dart';
import 'package:university_social/features/user_management/user_management_repository.dart';
import 'package:university_social/features/university_management/university_management.dart';
import 'package:university_social/features/university_management/university_management_repository.dart';
import 'package:university_social/features/invitation_management/invitation_management.dart';
import 'package:university_social/features/invitation_management/invitation_management_repository.dart';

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

class _FakeUniversityManagementRepository
    implements UniversityManagementRepository {
  @override
  Future<UniversityProfile> load() async => const UniversityProfile(
    id: 'university-1',
    name: 'EHEI University',
    status: 'ACTIVE',
  );

  @override
  Future<UniversityProfile> updateName(String name) async =>
      UniversityProfile(id: 'university-1', name: name, status: 'ACTIVE');
}

class _FakeInvitationManagementRepository
    implements InvitationManagementRepository {
  @override
  Future<List<AdministrativeInvitation>> list() async => const [];

  @override
  Future<AdministrativeInvitation> create({
    required String email,
    required String role,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AdministrativeInvitation> revoke(String id) {
    throw UnimplementedError();
  }
}

class _FakeFiliereManagementRepository implements FiliereManagementRepository {
  @override
  Future<List<FiliereSummary>> list() async => const [];

  @override
  Future<FiliereSummary> create({required String name, required String code}) {
    throw UnimplementedError();
  }

  @override
  Future<FiliereSummary> update({
    required String id,
    String? name,
    String? code,
    String? status,
  }) {
    throw UnimplementedError();
  }
}

class _FakeClassManagementRepository implements ClassManagementRepository {
  @override
  Future<List<ManagedClass>> list() async => const [];

  @override
  Future<ClassManagementOptions> options() async =>
      const ClassManagementOptions(filieres: [], professors: []);

  @override
  Future<ManagedClass> create({
    required String name,
    required String code,
    required String academicYear,
    required String filiereId,
    required String professorAdminId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedClass> update({
    required String id,
    String? name,
    String? code,
    String? academicYear,
    String? filiereId,
    String? professorAdminId,
    String? status,
  }) => throw UnimplementedError();
}

class _FakeUserManagementRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> list({
    String? query,
    String? role,
    String? status,
  }) async => const [];

  @override
  Future<ManagedUser> updateStatus({
    required String id,
    required String status,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('renders administrator dashboard statistics', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboardPage(
          repository: _FakeAdminDashboardRepository(),
          universityRepository: _FakeUniversityManagementRepository(),
          filiereRepository: _FakeFiliereManagementRepository(),
          classRepository: _FakeClassManagementRepository(),
          userRepository: _FakeUserManagementRepository(),
          invitationRepository: _FakeInvitationManagementRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('EHEI University'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Étudiants'), findsOneWidget);
    expect(find.text('Filières actives'), findsOneWidget);
    final emptyInvitations =
        find.byKey(const ValueKey('empty-recent-invitations'));
    await tester.scrollUntilVisible(
      emptyInvitations,
      500,
      scrollable: find.byType(ListView).first,
    );
    expect(emptyInvitations, findsOneWidget);
  });
}
