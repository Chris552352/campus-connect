import 'package:flutter/material.dart';

// Private conversation page creation.
class ConversationPage extends StatefulWidget {
  // The name of the contact for the conversation.
  final String contactName;

  const ConversationPage({super.key, required this.contactName});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  // Controller for the message input field.
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // List to store messages.
  final List<Map<String, dynamic>> _messages = [];

  // Sends a message.
  void _sendMessage() {
    final message = _messageController.text.trim();
    
    // Don't send empty messages.
    if (message.isEmpty) {
      return;
    }
    

    setState(() {
      _messages.add({
        'text': message,
        'isOwn': true,
        'time': TimeOfDay.now().format(context),
      });
    });

    // Clear the input field.
    _messageController.clear();
    _scrollToBottom();
  }

  //simulate receiving a message from the contact after sending a message
  void _receiveMessage(String message) {
    setState(() {
      _messages.add({
        'text': message,
        'isOwn': false,
        'time': TimeOfDay.now().format(context),
      });
    });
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
        actions: [
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () {
              // Simulate receiving a message from the contact.
              _receiveMessage('Hello! this is just a simulated response.');
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Displays the messages.
          Expanded(
            child: ListView.builder(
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
    _messageController.dispose();
    _scrollController.dispose();

    super.dispose();
  }
}
