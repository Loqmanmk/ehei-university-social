import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/invitation_management/invitation_management.dart';
import 'package:university_social/features/invitation_management/invitation_management_page.dart';
import 'package:university_social/features/invitation_management/invitation_management_repository.dart';

class _FakeInvitationRepository implements InvitationManagementRepository {
  final invitations = <AdministrativeInvitation>[];

  @override
  Future<List<AdministrativeInvitation>> list() async => invitations;

  @override
  Future<AdministrativeInvitation> create({
    required String email,
    required String role,
  }) async {
    final invitation = AdministrativeInvitation(
      id: 'invitation-1',
      email: email,
      role: role,
      status: 'PENDING',
      expiresAt: DateTime.now().add(const Duration(days: 1)),
    );
    invitations.add(invitation);
    return invitation;
  }

  @override
  Future<AdministrativeInvitation> revoke(String id) async {
    final index = invitations.indexWhere((item) => item.id == id);
    final old = invitations[index];
    final updated = AdministrativeInvitation(
      id: old.id,
      email: old.email,
      role: old.role,
      status: 'REVOKED',
      expiresAt: old.expiresAt,
    );
    invitations[index] = updated;
    return updated;
  }
}

void main() {
  testWidgets('displays a pending administrative invitation', (tester) async {
    final repository = _FakeInvitationRepository();
    repository.invitations.add(
      AdministrativeInvitation(
        id: 'invitation-1',
        email: 'student@ehei.ma',
        role: 'STUDENT',
        status: 'PENDING',
        expiresAt: DateTime(2030),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: InvitationManagementPage(repository: repository)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.byKey(const ValueKey('invitation-invitation-1')),
      findsOneWidget,
    );
    expect(find.text('student@ehei.ma'), findsOneWidget);
    expect(find.textContaining('En attente'), findsOneWidget);
    expect(find.byKey(const ValueKey('create-invitation')), findsOneWidget);
  });
}
