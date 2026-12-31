import 'dart:convert';

import '../../core/network/api_client.dart';
import 'user_management.dart';

abstract interface class UserManagementRepository {
  Future<List<ManagedUser>> list({String? query, String? role, String? status});

  Future<ManagedUser> updateStatus({
    required String id,
    required String status,
  });
}

class ApiUserManagementRepository implements UserManagementRepository {
  ApiUserManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ManagedUser>> list({
    String? query,
    String? role,
    String? status,
  }) async {
    final parameters = <String, String>{
      ...?query == null || query.isEmpty ? null : {'query': query},
      ...?role == null ? null : {'role': role},
      ...?status == null ? null : {'status': status},
    };
    final uri = Uri(path: '/admin/users', queryParameters: parameters);
    final response = await _apiClient.get(uri.toString());
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a user list');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ManagedUser.fromJson)
        .toList(growable: false);
  }

  @override
  Future<ManagedUser> updateStatus({
    required String id,
    required String status,
  }) async {
    final response = await _apiClient.patch(
      '/admin/users/$id/status',
      body: {'status': status},
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a user object');
    }
    return ManagedUser.fromJson(decoded);
  }
}
