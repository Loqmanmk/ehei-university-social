import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/class_feed/class_post.dart';

void main() {
  test('parses a class post and formats its author', () {
    final post = ClassPost.fromJson({
      'id': 'post-1',
      'content': 'Le TP est disponible.',
      'createdAt': '2026-11-29T10:00:00.000Z',
      'author': {
        'id': 'user-1',
        'firstName': 'Sara',
        'lastName': 'Amrani',
        'role': 'PROFESSOR',
      },
    });

    expect(post.content, 'Le TP est disponible.');
    expect(post.author?.displayName, 'Sara Amrani');
    expect(post.author?.role, 'PROFESSOR');
  });

  test('keeps the server-authorized deletion flag', () {
    final post = ClassPost.fromJson({
      'id': 'post-1',
      'content': 'Annonce importante',
      'createdAt': '2026-01-01T10:00:00Z',
      'canDelete': true,
    });

    expect(post.canDelete, isTrue);
  });

  test('rejects malformed posts instead of creating unsafe UI state', () {
    expect(
      () => ClassPost.fromJson({'id': 'post-1', 'content': 'incomplete'}),
      throwsA(isA<FormatException>()),
    );
  });
}
