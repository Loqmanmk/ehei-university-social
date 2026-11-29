class Conversation {
  const Conversation({
    required this.id,
    required this.type,
    required this.createdAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    final createdAt = json['createdAt'];
    if (id is! String || type is! String || createdAt is! String) {
      throw const FormatException('Invalid conversation response');
    }
    return Conversation(
      id: id,
      type: type,
      createdAt: DateTime.parse(createdAt).toLocal(),
    );
  }

  final String id;
  final String type;
  final DateTime createdAt;
}

class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    this.conversationId,
    this.senderId,
    this.sender,
  });

  factory DirectMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final content = json['content'];
    final createdAt = json['createdAt'];
    if (id is! String || content is! String || createdAt is! String) {
      throw const FormatException('Invalid direct message response');
    }
    return DirectMessage(
      id: id,
      content: content,
      createdAt: DateTime.parse(createdAt).toLocal(),
      conversationId: json['conversationId'] as String?,
      senderId: json['senderId'] as String?,
      sender: json['sender'] is Map<String, dynamic>
          ? MessageSender.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
    );
  }

  final String id;
  final String content;
  final DateTime createdAt;
  final String? conversationId;
  final String? senderId;
  final MessageSender? sender;
}

class MessageSender {
  const MessageSender({required this.id, this.firstName, this.lastName});

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Invalid message sender');
    }
    return MessageSender(
      id: id,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );
  }

  final String id;
  final String? firstName;
  final String? lastName;
}
