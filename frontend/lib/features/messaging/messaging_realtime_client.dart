import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/network/session_store.dart';

enum RealtimeStatus { disconnected, connecting, connected }

class RealtimeMessage {
  const RealtimeMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    this.conversationId,
    this.senderId,
  });

  factory RealtimeMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final content = json['content'];
    final createdAt = json['createdAt'];
    if (id is! String || content is! String || createdAt is! String) {
      throw const FormatException('Invalid realtime message');
    }
    return RealtimeMessage(
      id: id,
      content: content,
      createdAt: DateTime.parse(createdAt).toLocal(),
      conversationId: json['conversationId'] as String?,
      senderId: json['senderId'] as String?,
    );
  }

  final String id;
  final String content;
  final DateTime createdAt;
  final String? conversationId;
  final String? senderId;
}

class MessagingRealtimeClient {
  MessagingRealtimeClient({
    required String apiBaseUrl,
    SessionStore? sessionStore,
  }) : _namespaceUrl = '$apiBaseUrl/messaging',
       _sessionStore = sessionStore ?? const SessionStore();

  final String _namespaceUrl;
  final SessionStore _sessionStore;
  final _messagesController = StreamController<RealtimeMessage>.broadcast();
  final _statusController = StreamController<RealtimeStatus>.broadcast();
  io.Socket? _socket;

  Stream<RealtimeMessage> get messages => _messagesController.stream;
  Stream<RealtimeStatus> get statuses => _statusController.stream;

  bool get isConnected => _socket?.connected == true;

  Future<void> connect() async {
    if (_socket?.connected == true) return;
    final token = await _sessionStore.readAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('An access token is required for realtime messaging');
    }

    _statusController.add(RealtimeStatus.connecting);
    final socket = io.io(
      _namespaceUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1000)
          .build(),
    );
    _socket = socket;
    socket.onConnect((_) => _statusController.add(RealtimeStatus.connected));
    socket.onDisconnect(
      (_) => _statusController.add(RealtimeStatus.disconnected),
    );
    socket.onConnectError(
      (_) => _statusController.add(RealtimeStatus.disconnected),
    );
    socket.on('message:new', (data) {
      if (data is Map) {
        try {
          _messagesController.add(
            RealtimeMessage.fromJson(Map<String, dynamic>.from(data)),
          );
        } on FormatException {
          // Ignore malformed server events; REST remains the source of truth.
        }
      }
    });
    socket.connect();
  }

  void joinConversation(String conversationId) {
    _socket?.emit('conversation:join', {'conversationId': conversationId});
  }

  void sendMessage(String conversationId, String content) {
    _socket?.emit('message:send', {
      'conversationId': conversationId,
      'content': content,
    });
  }

  Future<void> dispose() async {
    _socket?.dispose();
    _socket = null;
    await _messagesController.close();
    await _statusController.close();
  }
}
