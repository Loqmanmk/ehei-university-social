import 'dart:convert';

import '../../core/network/api_client.dart';
import 'admin_dashboard.dart';

abstract interface class AdminDashboardRepository {
  Future<AdminDashboard> load();
}

class ApiAdminDashboardRepository implements AdminDashboardRepository {
  ApiAdminDashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AdminDashboard> load() async {
    final response = await _apiClient.get('/admin/dashboard');
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected an administrator dashboard object');
    }
    return AdminDashboard.fromJson(decoded);
  }
}
