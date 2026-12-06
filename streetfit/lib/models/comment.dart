class Comment {
  final String id;
  final String userId;
  final String username;
  final String body;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.userId,
    required this.username,
    required this.body,
    required this.createdAt,
  });

  factory Comment.fromMap(Map<String, dynamic> map) {
    // името на автора идва вложено: profiles -> username
    final profile = map['profiles'];
    final username =
        profile is Map<String, dynamic> ? profile['username'] as String? : null;

    return Comment(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      username: username ?? 'Потребител',
      body: map['body'] as String,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}