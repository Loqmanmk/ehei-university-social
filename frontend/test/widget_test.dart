import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/main.dart';

void main() {
  testWidgets('affiche le tableau de bord universitaire', (tester) async {
    await tester.pumpWidget(const UniversitySocialApp(signedIn: true));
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
}
