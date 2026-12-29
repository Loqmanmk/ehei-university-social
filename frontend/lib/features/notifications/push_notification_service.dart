import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../firebase_options.dart';
import 'device_token_repository.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService(this._tokens);

  final DeviceTokenRepository _tokens;
  StreamSubscription<String>? _tokenSubscription;
  String? _registeredToken;

  Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    if (Platform.isIOS && await messaging.getAPNSToken() == null) return;
    _tokenSubscription = messaging.onRegistered.listen(_register);
    await messaging.register();
  }

  Future<void> _register(String? token) async {
    if (token == null || token.isEmpty || token == _registeredToken) return;
    final platform = Platform.isIOS ? 'ios' : 'android';
    await _tokens.register(token: token, platform: platform);
    _registeredToken = token;
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
  }
}
