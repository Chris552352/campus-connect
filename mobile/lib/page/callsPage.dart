import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

//display the calls history of the user
class CallsPage extends StatefulWidget {
  const CallsPage({super.key});

  @override
  State<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends State<CallsPage> {
  final List<Map<String, String>> _calls = [
    {
      'name': 'John Doe',
      'time': '10:30 AM',
      'type': 'Incoming',
      'video': 'true',
    },
    {
      'name': 'Jane Smith',
      'time': 'Yesterday',
      'type': 'Outgoing',
      'video': 'false',
    },
    {
      'name': 'Alice Johnson',
      'time': '2 days ago',
      'type': 'Missed',
      'video': 'false',
    },
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calls')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('Starting a new call');
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add_call),

      ),
      body: ListView.builder(
        itemCount: _calls.length,
        itemBuilder: (context, index) {
          final call = _calls[index];

          return ListTile(
            leading: CircleAvatar(child: Text(call['name']![0])),
            title: Row(
              children: [
                Text(call['name']!),
                const SizedBox(width: 8),
                Icon(
                  call['type'] == 'incoming'
                      ? Icons.call_received
                      : call['type'] == 'outgoing'
                      ? Icons.call_made
                      : Icons.call_missed,
                  size: 16,

                  color: call['type'] == 'missed'
                      ? Colors.red
                      : call['type'] == 'Incoming'
                      ? Colors.green
                      : Colors.blue,
                ),
              ],
            ),
            subtitle: Text('${call['type']} - ${call['time']}'),
            trailing: Icon(
              call['video'] == 'true' ? Icons.videocam : Icons.call,

              color: call['type'] == 'missed'
                  ? Colors.red
                  : call['type'] == 'Incoming'
                  ? Colors.green
                  : Colors.blue,
            ),
            onTap: () {
              if (call['video'] == true) {
                print('Starting video call with ${call['name']}');
              } else {
                print('Starting audio call with ${call['name']}');
              }
              // Handle call item tap
            },
          );
        },
      ),
    );
  }
}
