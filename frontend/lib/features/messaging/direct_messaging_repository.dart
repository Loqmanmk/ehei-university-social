import 'dart:convert';

import '../../core/network/api_client.dart';
import 'direct_message.dart';

class DirectMessagingRepository {
  const DirectMessagingRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<Conversation> openDirect(String targetUserId) async {
    final response = await _apiClient.post(
      '/conversations/direct/$targetUserId',
    );
    return Conversation.fromJson(_decodeObject(response.body));
  }

  Future<List<DirectMessage>> listMessages(String conversationId) async {
    final response = await _apiClient.get(
      '/conversations/$conversationId/messages',
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a direct messages list');
    }
    return decoded
        .map((item) => DirectMessage.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<DirectMessage> sendMessage(
    String conversationId,
    String content,
  ) async {
    final response = await _apiClient.post(
      '/conversations/$conversationId/messages',
      body: {'content': content},
    );
    return DirectMessage.fromJson(_decodeObject(response.body));
  }

  Map<String, dynamic> _decodeObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected an object response');
    }
    return decoded;
  }
}
