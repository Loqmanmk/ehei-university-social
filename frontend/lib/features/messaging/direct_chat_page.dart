import 'dart:async';

import 'package:flutter/material.dart';

import 'direct_message.dart';
import 'direct_messaging_repository.dart';
import 'messaging_realtime_client.dart';

class DirectChatPage extends StatefulWidget {
  const DirectChatPage({
    required this.repository,
    required this.realtimeClient,
    required this.conversationId,
    super.key,
  });

  final DirectMessagingRepository repository;
  final MessagingRealtimeClient realtimeClient;
  final String conversationId;

  @override
  State<DirectChatPage> createState() => _DirectChatPageState();
}

class _DirectChatPageState extends State<DirectChatPage> {
  final _composerController = TextEditingController();
  final _messages = <DirectMessage>[];
  late Future<List<DirectMessage>>? _historyFuture;
  StreamSubscription<RealtimeMessage>? _messageSubscription;
  StreamSubscription<RealtimeStatus>? _statusSubscription;
  RealtimeStatus _status = RealtimeStatus.disconnected;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _historyFuture = widget.conversationId.isEmpty
        ? null
        : widget.repository.listMessages(widget.conversationId);
    _messageSubscription = widget.realtimeClient.messages.listen(
      _onRealtimeMessage,
    );
    _statusSubscription = widget.realtimeClient.statuses.listen((status) {
      if (mounted) setState(() => _status = status);
    });
    if (widget.conversationId.isNotEmpty) {
      _connectRealtime();
    }
  }

  Future<void> _connectRealtime() async {
    try {
      await widget.realtimeClient.connect();
      widget.realtimeClient.joinConversation(widget.conversationId);
    } catch (_) {
      if (mounted) setState(() => _status = RealtimeStatus.disconnected);
    }
  }

  void _onRealtimeMessage(RealtimeMessage event) {
    if (!mounted || event.conversationId != widget.conversationId) return;
    if (_messages.any((message) => message.id == event.id)) return;
    setState(() {
      _messages.add(
        DirectMessage(
          id: event.id,
          conversationId: event.conversationId,
          senderId: event.senderId,
          content: event.content,
          createdAt: event.createdAt,
        ),
      );
    });
  }

  Future<void> _send() async {
    final content = _composerController.text.trim();
    if (content.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      if (widget.realtimeClient.isConnected) {
        widget.realtimeClient.sendMessage(widget.conversationId, content);
      } else {
        final message = await widget.repository.sendMessage(
          widget.conversationId,
          content,
        );
        _onRestMessage(message);
      }
      _composerController.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message non envoyé. Réessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _onRestMessage(DirectMessage message) {
    if (_messages.any((item) => item.id == message.id)) return;
    setState(() => _messages.add(message));
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _statusSubscription?.cancel();
    _composerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_historyFuture == null) return const _ConversationSetupCard();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Messages',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Icon(
                Icons.circle,
                size: 10,
                color: _status == RealtimeStatus.connected
                    ? Colors.green
                    : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                _status == RealtimeStatus.connected ? 'En ligne' : 'Hors ligne',
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<DirectMessage>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Impossible de charger la conversation.'),
                );
              }
              if (_messages.isEmpty && snapshot.data != null) {
                _messages.addAll(snapshot.data!.reversed);
              }
              if (_messages.isEmpty) {
                return const Center(child: Text('Commencez la conversation.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Card(
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(message.content),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _composerController,
                    maxLength: 5000,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Écrire un message…',
                      counterText: '',
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  tooltip: 'Envoyer',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConversationSetupCard extends StatelessWidget {
  const _ConversationSetupCard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Card(
          elevation: 0,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Configurez DEFAULT_CONVERSATION_ID pour ouvrir une conversation de test.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
