import 'dart:convert';

import '../../core/network/api_client.dart';
import 'filiere_management.dart';

abstract interface class FiliereManagementRepository {
  Future<List<FiliereSummary>> list();

  Future<FiliereSummary> create({required String name, required String code});

  Future<FiliereSummary> update({
    required String id,
    String? name,
    String? code,
    String? status,
  });
}

class ApiFiliereManagementRepository implements FiliereManagementRepository {
  ApiFiliereManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<FiliereSummary>> list() async {
    final response = await _apiClient.get('/admin/filieres');
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a filiere list');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(FiliereSummary.fromJson)
        .toList(growable: false);
  }

  @override
  Future<FiliereSummary> create({required String name, required String code}) {
    return _send('/admin/filieres', {'name': name, 'code': code});
  }

  @override
  Future<FiliereSummary> update({
    required String id,
    String? name,
    String? code,
    String? status,
  }) {
    return _send('/admin/filieres/$id', {
      ...?name == null ? null : {'name': name},
      ...?code == null ? null : {'code': code},
      ...?status == null ? null : {'status': status},
    });
  }

  Future<FiliereSummary> _send(String path, Map<String, String> body) async {
    final response = path == '/admin/filieres'
        ? await _apiClient.post(path, body: body)
        : await _apiClient.patch(path, body: body);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a filiere object');
    }
    return FiliereSummary.fromJson(decoded);
  }
}
