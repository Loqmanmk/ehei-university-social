import 'dart:convert';

import '../../core/network/api_client.dart';
import 'class_management.dart';

abstract interface class ClassManagementRepository {
  Future<List<ManagedClass>> list();

  Future<ClassManagementOptions> options();

  Future<ManagedClass> create({
    required String name,
    required String code,
    required String academicYear,
    required String filiereId,
    required String professorAdminId,
  });

  Future<ManagedClass> update({
    required String id,
    String? name,
    String? code,
    String? academicYear,
    String? filiereId,
    String? professorAdminId,
    String? status,
  });
}

class ApiClassManagementRepository implements ClassManagementRepository {
  ApiClassManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ManagedClass>> list() async {
    final response = await _apiClient.get('/admin/classes');
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a class list');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ManagedClass.fromJson)
        .toList(growable: false);
  }

  @override
  Future<ClassManagementOptions> options() async {
    final response = await _apiClient.get('/admin/classes/options');
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected class management options');
    }
    return ClassManagementOptions.fromJson(decoded);
  }

  @override
  Future<ManagedClass> create({
    required String name,
    required String code,
    required String academicYear,
    required String filiereId,
    required String professorAdminId,
  }) {
    return _send('/admin/classes', {
      'name': name,
      'code': code,
      'academicYear': academicYear,
      'filiereId': filiereId,
      'professorAdminId': professorAdminId,
    });
  }

  @override
  Future<ManagedClass> update({
    required String id,
    String? name,
    String? code,
    String? academicYear,
    String? filiereId,
    String? professorAdminId,
    String? status,
  }) {
    return _send('/admin/classes/$id', {
      ...?name == null ? null : {'name': name},
      ...?code == null ? null : {'code': code},
      ...?academicYear == null ? null : {'academicYear': academicYear},
      ...?filiereId == null ? null : {'filiereId': filiereId},
      ...?professorAdminId == null
          ? null
          : {'professorAdminId': professorAdminId},
      ...?status == null ? null : {'status': status},
    });
  }

  Future<ManagedClass> _send(String path, Map<String, String> body) async {
    final response = path == '/admin/classes'
        ? await _apiClient.post(path, body: body)
        : await _apiClient.patch(path, body: body);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a class object');
    }
    return ManagedClass.fromJson(decoded);
  }
}
