class Message {
  final int id;
  final String content;
  final String role; // 'user' | 'assistant'
  final int conversationId;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.content,
    required this.role,
    required this.conversationId,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as int,
        content: json['content'] as String,
        role: json['role'] as String,
        conversationId: json['conversationId'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  bool get isUser => role == 'user';
}
