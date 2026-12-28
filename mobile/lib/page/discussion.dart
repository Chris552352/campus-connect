import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/chat_socket.dart';
import '../services/session.dart';

// Private conversation page creation.
class ConversationPage extends StatefulWidget {
  // The name of the contact for the conversation.
  final String contactName;
  final String conversationId;

  const ConversationPage({
    super.key,
    required this.contactName,
    required this.conversationId,
  });

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  // Controller for the message input field.
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // List to store messages.
  final List<Map<String, dynamic>> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ChatSocket.instance.addMessageListener(_onIncoming);
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final data = await Api.get('/conversations/${widget.conversationId}/messages');
      await Api.post('/conversations/${widget.conversationId}/read', {});
      if (!mounted) {
        return;
      }
      setState(() {
        _messages
          ..clear()
          ..addAll((data as List).map(_fromServer));
        _loading = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _fromServer(dynamic item) {
    final message = Map<String, dynamic>.from(item as Map);
    final createdAt = DateTime.parse(message['createdAt'] as String).toLocal();
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return {
      'id': message['id'],
      'text': message['body'],
      'isOwn': message['senderId'] == Session.userId,
      'time': '$hour:$minute',
    };
  }

  void _onIncoming(dynamic data) {
    if (!mounted || data is! Map || data['conversationId'] != widget.conversationId) {
      return;
    }
    final message = _fromServer(data);
    if (_messages.any((item) => item['id'] == message['id'])) {
      return;
    }
    setState(() => _messages.add(message));
    Api.post('/conversations/${widget.conversationId}/read', {});
    _scrollToBottom();
  }

  // Sends a message.
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    // Don't send empty messages.
    if (message.isEmpty) {
      return;
    }

    _messageController.clear();
    try {
      final created = await Api.post('/conversations/${widget.conversationId}/messages', {
        'body': message,
      });
      _onIncoming(created);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message was not sent')),
      );
    }
  }

void _scrollToBottom() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  });
}
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top bar displaying the contact name.
      appBar: AppBar(
        title: Text(widget.contactName),
        actions: const [],
      ),

      body: Column(
        children: [
          // Displays the messages.
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                //check if the message is sent by the user or received from the contact
                final isOwnMessage = message['isOwn'] as bool;
                return Align(
                  alignment: isOwnMessage
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 10,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isOwnMessage ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message['text'],
                          style: TextStyle(
                            color: isOwnMessage ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          message['time'],
                          style: TextStyle(
                            color: isOwnMessage
                                ? Colors.white70
                                : Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Message input area.
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Write a message...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),

                // Send button.
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: Colors.blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Releases the controller when the page is closed.
  @override
  void dispose() {
    ChatSocket.instance.removeMessageListener(_onIncoming);
    _messageController.dispose();
    _scrollController.dispose();

    super.dispose();
  }
}
