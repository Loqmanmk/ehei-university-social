import 'dart:convert';

import '../../core/network/api_client.dart';
import 'class_post.dart';

class ClassPostsRepository {
  const ClassPostsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ClassPost>> listForClass(String classGroupId) async {
    final response = await _apiClient.get('/classes/$classGroupId/posts');
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a class posts list');
    }
    return decoded
        .map((item) => ClassPost.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> create(String classGroupId, String content) async {
    await _apiClient.post(
      '/classes/$classGroupId/posts',
      body: {'content': content},
    );
  }

  Future<void> delete(String classGroupId, String postId) async {
    await _apiClient.delete('/classes/$classGroupId/posts/$postId');
  }
}
