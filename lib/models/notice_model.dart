class NoticeModel {
  final String id;
  final String title;
  final String body;
  final String author;
  final DateTime createdAt;

  NoticeModel({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'author': author,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NoticeModel.fromMap(Map<dynamic, dynamic> m) => NoticeModel(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        body: m['body'] ?? '',
        author: m['author'] ?? 'Admin',
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
      );
}