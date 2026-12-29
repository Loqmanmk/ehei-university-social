import '../../core/network/api_client.dart';

class DeviceTokenRepository {
  const DeviceTokenRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<void> register({
    required String token,
    required String platform,
  }) async {
    await _apiClient.post(
      '/me/device-tokens',
      body: {'token': token, 'platform': platform},
    );
  }

  Future<void> revoke({required String token, required String platform}) async {
    await _apiClient.delete(
      '/me/device-tokens',
      body: {'token': token, 'platform': platform},
    );
  }
}
