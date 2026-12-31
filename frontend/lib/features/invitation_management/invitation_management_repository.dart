import 'dart:convert';

import '../../core/network/api_client.dart';
import 'invitation_management.dart';

abstract interface class InvitationManagementRepository {
  Future<List<AdministrativeInvitation>> list();

  Future<AdministrativeInvitation> create({required String email, required String role});

  Future<AdministrativeInvitation> revoke(String id);
}

class ApiInvitationManagementRepository implements InvitationManagementRepository {
  ApiInvitationManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AdministrativeInvitation>> list() async {
    final response = await _apiClient.get('/admin/invitations');
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) throw const FormatException('Expected invitation list');
    return decoded.whereType<Map<String, dynamic>>().map(AdministrativeInvitation.fromJson).toList(growable: false);
  }

  @override
  Future<AdministrativeInvitation> create({required String email, required String role}) async {
    final response = await _apiClient.post('/admin/invitations', body: {'email': email, 'role': role});
    return _parse(response.body);
  }

  @override
  Future<AdministrativeInvitation> revoke(String id) async {
    final response = await _apiClient.delete('/admin/invitations/$id');
    return _parse(response.body);
  }

  AdministrativeInvitation _parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) throw const FormatException('Expected invitation object');
    return AdministrativeInvitation.fromJson(decoded);
  }
}
