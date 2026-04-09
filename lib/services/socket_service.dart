import 'package:socket_io_client/socket_io_client.dart' as io;
import '../models/message.dart';

typedef MessageCallback = void Function(Message message);
typedef ErrorCallback = void Function(String error);

class SocketService {
  late final io.Socket _socket;
  MessageCallback? onNewMessage;
  ErrorCallback? onError;

  SocketService(String token) {
    _socket = io.io(
      'http://localhost:3000',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    _socket.on('newMessage', (data) {
      if (onNewMessage != null) {
        onNewMessage!(Message.fromJson(data as Map<String, dynamic>));
      }
    });

    _socket.on('error', (data) {
      if (onError != null) {
        onError!(data.toString());
      }
    });
  }

  void connect() => _socket.connect();

  void disconnect() => _socket.disconnect();

  void joinConversation(int conversationId) =>
      _socket.emit('joinConversation', conversationId);

  void leaveConversation(int conversationId) =>
      _socket.emit('leaveConversation', conversationId);

  void sendMessage(int conversationId, String content) =>
      _socket.emit('sendMessage', [conversationId, content, 'user']);

  void getHistory(int conversationId) =>
      _socket.emit('getHistory', conversationId);

  bool get isConnected => _socket.connected;
}
