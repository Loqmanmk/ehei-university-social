import 'package:flutter_test/flutter_test.dart';
import 'package:university_social/core/config/app_config.dart';

void main() {
  test('uses the Android emulator API default', () {
    expect(AppConfig.fromEnvironment().apiBaseUrl, 'http://10.0.2.2:3000');
  });
}
