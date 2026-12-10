
import 'package:flutter/material.dart';
import '../page/discussion.dart';

// Main widget of the chat page.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

  // Sample conversations displayed on the chat page.
  // These data will later come from the database.
  final List<_Chat> _chats = const [
    _Chat(
      name: 'John',
      message: 'Hey, how are you?',
      time: '08:30',
      unreadCount: 2,
      isOnline: true,
    ),
    _Chat(
      name: 'Sarah',
      message: 'See you tomorrow!',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: true,
    ),
    _Chat(
      name: 'Michael',
      message: 'I sent you the document.',
      time: 'Yesterday',
      unreadCount: 1,
      isOnline: false,
    ),
    _Chat(
      name: 'Emma',
      message: 'Thank you!',
      time: 'Monday',
      unreadCount: 0,
      isOnline: false,
    ),
  ];

  // Controls the search field.
  final TextEditingController _searchController =
      TextEditingController();

  // Stores the text entered by the user.
  String _searchQuery = '';

  // Returns conversations matching the search.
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

  // Builds the unread messages counter.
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

  // Builds one conversation item.
  Widget _buildChatItem(_Chat chat) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),

      // Displays the contact's profile picture placeholder.
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: Colors.blue.shade100,
            child: Text(
              chat.name.isEmpty
                  ? '?'
                  : chat.name.substring(0, 1),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),

          // Shows a green dot when the contact is online.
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

      // Displays the contact's name.
      title: Text(
        chat.name,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),

      // Displays the last message.
      subtitle: Text(
        chat.message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      // Displays the time and unread message count.
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            chat.time,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),

          // Displays the counter only when messages are unread.
          if (chat.unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: _buildUnreadBadge(chat.unreadCount),
            ),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConversationPage(
            contactName: chat.name,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Gets the conversations matching the search.
    final filteredChats = _filteredChats;

    return Scaffold(
      // Top application bar.
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        // Actions displayed on the right side.
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),

      // Main content of the chat page.
      body: Column(
        children: [
          // Search field.
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,

              // Updates the search whenever the user types.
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

          // Displays the filtered conversations.
          Expanded(
            child: filteredChats.isEmpty
                ? const Center(
                    child: Text(
                      'No conversations found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredChats.length,
                    itemBuilder: (context, index) {
                      return _buildChatItem(
                        filteredChats[index],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Releases the search controller when the page is closed.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Represents one conversation.
class _Chat {
  const _Chat({
    required this.name,
    required this.message,
    required this.time,
    required this.unreadCount,
    required this.isOnline,
  });

  // Contact information.
  final String name;
  final String message;
  final String time;

  // Number of unread messages.
  final int unreadCount;

  // Contact connection status.
  final bool isOnline;
}
