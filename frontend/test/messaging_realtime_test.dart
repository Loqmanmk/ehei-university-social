import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/messaging/messaging_realtime_client.dart';

void main() {
  test('parses a realtime message event', () {
    final message = RealtimeMessage.fromJson({
      'id': 'message-1',
      'conversationId': 'conversation-1',
      'senderId': 'user-1',
      'content': 'Message instantané',
      'createdAt': '2026-11-29T10:01:00.000Z',
    });

    expect(message.id, 'message-1');
    expect(message.conversationId, 'conversation-1');
  });

  test('rejects malformed realtime events', () {
    expect(
      () => RealtimeMessage.fromJson({'id': 'message-1'}),
      throwsA(isA<FormatException>()),
    );
  });
}
