import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/class_feed/class_comment.dart';

void main() {
  test('parses a comment with author and server deletion permission', () {
    final comment = ClassComment.fromJson({
      'id': 'comment-1',
      'content': 'Merci pour le partage !',
      'createdAt': '2026-01-01T10:00:00Z',
      'canDelete': true,
      'author': {'id': 'user-1', 'firstName': 'Sara', 'lastName': 'Amrani'},
    });

    expect(comment.content, 'Merci pour le partage !');
    expect(comment.author.displayName, 'Sara Amrani');
    expect(comment.canDelete, isTrue);
  });

  test('rejects a comment without an author', () {
    expect(
      () => ClassComment.fromJson({
        'id': 'comment-1',
        'content': 'Réponse',
        'createdAt': '2026-01-01T10:00:00Z',
      }),
      throwsA(isA<FormatException>()),
    );
  });
}
