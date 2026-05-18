import '../../core/utils/date_utils.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.kind = 'general',
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final DateTime createdAt;
  final String kind;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'createdAt': toTimestamp(createdAt),
      'kind': kind,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      createdAt: parseFirestoreDate(map['createdAt']),
      kind: map['kind'] as String? ?? 'general',
    );
  }
}
