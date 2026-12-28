import 'dart:convert';

import '../../core/network/api_client.dart';
import 'university_catalog.dart';

abstract interface class UniversityCatalogRepository {
  Future<List<UniversityFiliere>> listFilieres();

  Future<List<UniversityClass>> listClasses();
}

class ApiUniversityCatalogRepository implements UniversityCatalogRepository {
  const ApiUniversityCatalogRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<UniversityFiliere>> listFilieres() async {
    final response = await _apiClient.get('/filieres');
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a filieres list');
    }
    return decoded
        .map((item) => UniversityFiliere.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<UniversityClass>> listClasses() async {
    final response = await _apiClient.get('/classes');
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a classes list');
    }
    return decoded
        .map((item) => UniversityClass.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
