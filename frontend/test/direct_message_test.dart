import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/features/messaging/direct_message.dart';

void main() {
  test('parses a conversation response', () {
    final conversation = Conversation.fromJson({
      'id': 'conversation-1',
      'type': 'DIRECT',
      'createdAt': '2026-11-29T10:00:00.000Z',
    });

    expect(conversation.id, 'conversation-1');
    expect(conversation.type, 'DIRECT');
  });

  test('parses a message with sender metadata', () {
    final message = DirectMessage.fromJson({
      'id': 'message-1',
      'conversationId': 'conversation-1',
      'senderId': 'user-1',
      'content': 'Bonjour !',
      'createdAt': '2026-11-29T10:01:00.000Z',
      'sender': {'id': 'user-1', 'firstName': 'Omar', 'lastName': 'Naji'},
    });

    expect(message.content, 'Bonjour !');
    expect(message.sender?.firstName, 'Omar');
  });
}
