import 'package:dio/dio.dart';
import '../models/conversation.dart';

const _baseUrl = 'http://localhost:3000';

class ChatService {
  final Dio _dio;

  ChatService(String token)
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          headers: {'Authorization': 'Bearer $token'},
        ));

  Future<List<Conversation>> getConversations() async {
    final response = await _dio.get('/chat/conversations');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Conversation> createConversation() async {
    final response = await _dio.post('/chat/conversations');
    return Conversation.fromJson(response.data as Map<String, dynamic>);
  }
}
