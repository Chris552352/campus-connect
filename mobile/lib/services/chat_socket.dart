import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config.dart';
import 'session.dart';

typedef SocketHandler = void Function(dynamic data);

class ChatSocket {
  ChatSocket._();

  static final ChatSocket instance = ChatSocket._();
  io.Socket? _socket;
  final List<SocketHandler> _messageHandlers = [];
  final List<SocketHandler> _presenceHandlers = [];

  void connect() {
    final token = Session.token;
    if (token == null || _socket != null) {
      return;
    }

    final socket = io.io(
      apiBase,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .build(),
    );
    socket.on('message:new', (data) {
      for (final handler in List<SocketHandler>.from(_messageHandlers)) {
        handler(data);
      }
    });
    socket.on('presence', (data) {
      for (final handler in List<SocketHandler>.from(_presenceHandlers)) {
        handler(data);
      }
    });
    _socket = socket;
    socket.connect();
  }

  void addMessageListener(SocketHandler handler) {
    _messageHandlers.add(handler);
  }

  void removeMessageListener(SocketHandler handler) {
    _messageHandlers.remove(handler);
  }

  void addPresenceListener(SocketHandler handler) {
    _presenceHandlers.add(handler);
  }

  void removePresenceListener(SocketHandler handler) {
    _presenceHandlers.remove(handler);
  }
}
