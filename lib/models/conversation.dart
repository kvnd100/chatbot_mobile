class Conversation {
  final int id;
  final String title;
  final DateTime createdAt;

  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as int,
        title: (json['title'] as String?) ?? 'New Conversation',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
