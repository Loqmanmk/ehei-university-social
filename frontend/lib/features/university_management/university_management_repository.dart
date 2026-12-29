import 'dart:convert';

import '../../core/network/api_client.dart';
import 'university_management.dart';

abstract interface class UniversityManagementRepository {
  Future<UniversityProfile> load();

  Future<UniversityProfile> updateName(String name);
}

class ApiUniversityManagementRepository
    implements UniversityManagementRepository {
  ApiUniversityManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UniversityProfile> load() async {
    final response = await _apiClient.get('/admin/university');
    return _parse(response.body);
  }

  @override
  Future<UniversityProfile> updateName(String name) async {
    final response = await _apiClient.patch(
      '/admin/university',
      body: {'name': name},
    );
    return _parse(response.body);
  }

  UniversityProfile _parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a university object');
    }
    return UniversityProfile.fromJson(decoded);
  }
}
