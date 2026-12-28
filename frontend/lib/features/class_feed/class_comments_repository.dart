import 'dart:convert';

import '../../core/network/api_client.dart';
import 'class_comment.dart';

class ClassCommentsRepository {
  const ClassCommentsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ClassComment>> listForPost(
    String classGroupId,
    String postId,
  ) async {
    final response = await _apiClient.get(
      '/classes/$classGroupId/posts/$postId/comments',
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a comments list');
    }
    return decoded
        .map((item) => ClassComment.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> create(
    String classGroupId,
    String postId,
    String content,
  ) async {
    await _apiClient.post(
      '/classes/$classGroupId/posts/$postId/comments',
      body: {'content': content},
    );
  }

  Future<void> delete(
    String classGroupId,
    String postId,
    String commentId,
  ) async {
    await _apiClient.delete(
      '/classes/$classGroupId/posts/$postId/comments/$commentId',
    );
  }
}
