import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/certificate_request.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Stream<List<AppNotification>> watchUserNotifications(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final notifications =
              snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
                final data = doc.data();
                data.putIfAbsent('id', () => doc.id);
                return AppNotification.fromMap(data);
              }).toList()
                ..sort(
                  (AppNotification a, AppNotification b) =>
                      b.createdAt.compareTo(a.createdAt),
                );
          return notifications;
        });
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    String kind = 'general',
  }) async {
    final doc = _notifications.doc();
    final notification = AppNotification(
      id: doc.id,
      userId: userId,
      title: title,
      message: message,
      createdAt: DateTime.now(),
      kind: kind,
    );
    await doc.set(notification.toMap());
  }

  Future<void> notifyRequestStatus({
    required CertificateRequest request,
    required RequestStatus status,
  }) async {
    await createNotification(
      userId: request.studentId,
      title:
          status == RequestStatus.accepted
              ? 'Request accepted'
              : 'Request declined',
      message:
          'Your ${request.type} has been ${status == RequestStatus.accepted ? 'accepted' : 'declined'}.',
      kind: 'request_status',
    );
  }

  Future<void> notifyDocumentReady(CertificateRequest request) async {
    await createNotification(
      userId: request.studentId,
      title: 'Document ready',
      message:
          'Your ${request.type} is ready for pickup at the administration office.',
      kind: 'document_ready',
    );
  }

  Future<void> sendAnnouncement({
    required List<AppUser> recipients,
    required String title,
    required String message,
  }) async {
    final batch = _firestore.batch();
    for (final user in recipients) {
      final doc = _notifications.doc();
      final notification = AppNotification(
        id: doc.id,
        userId: user.uid,
        title: title,
        message: message,
        createdAt: DateTime.now(),
        kind: 'announcement',
      );
      batch.set(doc, notification.toMap());
    }
    await batch.commit();
  }
}
