import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../services/chat_service.dart';
import '../services/socket_service.dart';
import 'auth_provider.dart';

final chatServiceProvider = Provider<ChatService?>((ref) {
  final token = ref.watch(authProvider).token;
  if (token == null) return null;
  return ChatService(token);
});

final socketServiceProvider = Provider<SocketService?>((ref) {
  final token = ref.watch(authProvider).token;
  if (token == null) return null;
  final socket = SocketService(token);
  socket.connect();
  ref.onDispose(socket.disconnect);
  return socket;
});

// Conversations list
final conversationsProvider =
    StateNotifierProvider<ConversationsNotifier, AsyncValue<List<Conversation>>>(
        (ref) {
  return ConversationsNotifier(ref.watch(chatServiceProvider));
});

class ConversationsNotifier
    extends StateNotifier<AsyncValue<List<Conversation>>> {
  final ChatService? _chatService;

  ConversationsNotifier(this._chatService)
      : super(const AsyncValue.loading()) {
    if (_chatService != null) load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _chatService!.getConversations());
  }

  Future<Conversation?> createConversation() async {
    try {
      final conv = await _chatService!.createConversation();
      state = AsyncValue.data([
        conv,
        ...state.valueOrNull ?? [],
      ]);
      return conv;
    } catch (_) {
      return null;
    }
  }
}

// Messages for a single conversation
class MessagesNotifier extends StateNotifier<List<Message>> {
  final SocketService _socket;
  final int conversationId;

  MessagesNotifier(this._socket, this.conversationId) : super([]) {
    _socket.onNewMessage = _onMessage;
    _socket.joinConversation(conversationId);
    _socket.getHistory(conversationId);
  }

  void _onMessage(Message msg) {
    if (msg.conversationId == conversationId) {
      state = [...state, msg];
    }
  }

  void sendMessage(String content) {
    _socket.sendMessage(conversationId, content);
  }

  @override
  void dispose() {
    _socket.leaveConversation(conversationId);
    _socket.onNewMessage = null;
    super.dispose();
  }
}

final messagesProvider = StateNotifierProvider.family<MessagesNotifier,
    List<Message>, int>((ref, conversationId) {
  final socket = ref.watch(socketServiceProvider);
  if (socket == null) throw StateError('Not authenticated');
  return MessagesNotifier(socket, conversationId);
});
