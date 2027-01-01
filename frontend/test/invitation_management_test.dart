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
  testWidgets('creates and displays an administrative invitation',
      (tester) async {
    final repository = _FakeInvitationRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: InvitationManagementPage(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aucune invitation.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('create-invitation')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'student@ehei.ma');
    await tester.ensureVisible(find.byKey(const ValueKey('submit-invitation')));
    await tester.tap(find.byKey(const ValueKey('submit-invitation')));
    await tester.pumpAndSettle();

    expect(find.text('student@ehei.ma'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);
  });
}
