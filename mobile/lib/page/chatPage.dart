import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/chat_socket.dart';
import 'discussion.dart';

// Main widget of the chat page.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<_Chat> _chats = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    ChatSocket.instance.connect();
    ChatSocket.instance.addMessageListener(_onIncoming);
    ChatSocket.instance.addPresenceListener(_onPresence);
    _loadChats();
  }

  void _onIncoming(dynamic _) {
    _loadChats();
  }

  void _onPresence(dynamic data) {
    if (data is! Map) {
      return;
    }
    final userId = data['userId'];
    final online = data['online'] == true;
    setState(() {
      _chats = [
        for (final chat in _chats)
          if (chat.contactId == userId) chat.copyWith(isOnline: online) else chat,
      ];
    });
  }

  Future<void> _loadChats() async {
    try {
      final data = await Api.get('/conversations');
      final chats = (data as List)
          .map((item) => _Chat.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      if (!mounted) {
        return;
      }
      setState(() {
        _chats = chats;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = 'Cannot load conversations';
      });
    }
  }

  Future<void> _startChat() async {
    try {
      final data = await Api.get('/users');
      if (!mounted) {
        return;
      }
      final users = (data as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      if (!mounted) {
        return;
      }
      final selected = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          if (users.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No other students are registered yet.'),
            );
          }
          return ListView(
            children: [
              const ListTile(title: Text('New conversation')),
              for (final user in users)
                ListTile(
                  title: Text(user['fullName'] as String? ?? ''),
                  subtitle: Text(user['matricule'] as String? ?? ''),
                  onTap: () => Navigator.pop(context, user),
                ),
            ],
          );
        },
      );
      if (selected == null) {
        return;
      }
      final created = await Api.post('/conversations', {'userId': selected['id']});
      if (!mounted) {
        return;
      }
      await _loadChats();
      if (!mounted) {
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConversationPage(
            conversationId: created['id'] as String,
            contactName: created['contactName'] as String? ?? '',
          ),
        ),
      );
      _loadChats();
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
        const SnackBar(content: Text('Cannot start a conversation')),
      );
    }
  }

  List<_Chat> get _filteredChats {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _chats;
    }
    return _chats.where((chat) {
      return chat.name.toLowerCase().contains(query) ||
          chat.message.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildUnreadBadge(int count) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildChatItem(_Chat chat) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: Colors.blue.shade100,
            child: Text(
              chat.name.isEmpty ? '?' : chat.name.substring(0, 1),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          if (chat.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        chat.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        chat.message.isEmpty ? 'No messages yet' : chat.message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            chat.time,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (chat.unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: _buildUnreadBadge(chat.unreadCount),
            ),
        ],
      ),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ConversationPage(
              conversationId: chat.id,
              contactName: chat.name,
            ),
          ),
        );
        _loadChats();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredChats = _filteredChats;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _startChat,
            icon: const Icon(Icons.person_add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : RefreshIndicator(
                        onRefresh: _loadChats,
                        child: filteredChats.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(
                                    child: Text(
                                      'No conversations found.',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                itemCount: filteredChats.length,
                                itemBuilder: (context, index) {
                                  return _buildChatItem(filteredChats[index]);
                                },
                              ),
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    ChatSocket.instance.removeMessageListener(_onIncoming);
    ChatSocket.instance.removePresenceListener(_onPresence);
    _searchController.dispose();
    super.dispose();
  }
}

class _Chat {
  const _Chat({
    required this.id,
    required this.contactId,
    required this.name,
    required this.message,
    required this.time,
    required this.unreadCount,
    required this.isOnline,
  });

  factory _Chat.fromJson(Map<String, dynamic> json) {
    return _Chat(
      id: json['id'] as String,
      contactId: json['contactId'] as String,
      name: json['contactName'] as String? ?? '',
      message: json['lastMessage'] as String? ?? '',
      time: _formatTime(json['lastMessageAt'] as String?),
      unreadCount: json['unreadCount'] as int? ?? 0,
      isOnline: json['isOnline'] == true,
    );
  }

  final String id;
  final String contactId;
  final String name;
  final String message;
  final String time;
  final int unreadCount;
  final bool isOnline;

  _Chat copyWith({bool? isOnline}) {
    return _Chat(
      id: id,
      contactId: contactId,
      name: name,
      message: message,
      time: time,
      unreadCount: unreadCount,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}

String _formatTime(String? iso) {
  if (iso == null || iso.isEmpty) {
    return '';
  }
  final date = DateTime.parse(iso).toLocal();
  final now = DateTime.now();
  final sameDay =
      date.year == now.year && date.month == now.month && date.day == now.day;
  if (sameDay) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
  return '${date.day}/${date.month}';
}
