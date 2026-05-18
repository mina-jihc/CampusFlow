import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/date_utils.dart';
import '../models/app_user.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((DocumentSnapshot<Map<String, dynamic>> doc) {
      final data = doc.data();
      if (data == null) {
        return null;
      }
      data.putIfAbsent('uid', () => doc.id);
      return AppUser.fromMap(data);
    });
  }

  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
    required String institution,
    required String avatar,
  }) async {
    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: role,
      institution: institution,
      avatar: avatar,
      createdAt: DateTime.now(),
      clearance: defaultClearance(),
    );
    await _users.doc(uid).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<List<AppUser>> watchStudents(String institution) {
    return _users
        .where('role', isEqualTo: UserRole.student.key)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final students =
              snapshot.docs
                  .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
                    final data = doc.data();
                    data.putIfAbsent('uid', () => doc.id);
                    return AppUser.fromMap(data);
                  })
                  .where((AppUser user) => user.institution == institution)
                  .toList()
                ..sort((AppUser a, AppUser b) => a.name.compareTo(b.name));
          return students;
        });
  }

  Future<List<AppUser>> fetchStudents(String institution) async {
    final snapshot = await _users.where('role', isEqualTo: UserRole.student.key).get();
    final students =
        snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
              final data = doc.data();
              data.putIfAbsent('uid', () => doc.id);
              return AppUser.fromMap(data);
            })
            .where((AppUser user) => user.institution == institution)
            .toList()
          ..sort((AppUser a, AppUser b) => a.name.compareTo(b.name));
    return students;
  }

  Future<void> updateClearance({
    required String studentId,
    required String department,
    required ClearanceStatus status,
    required UserRole actorRole,
  }) async {
    await _users.doc(studentId).set(<String, dynamic>{
      'clearance': <String, dynamic>{
        department: <String, dynamic>{
          'department': department,
          'status': status.name,
          'approvalMode': 'manual',
          'updatedAt': toTimestamp(DateTime.now()),
          'approvedByRole': actorRole.key,
        },
      },
    }, SetOptions(merge: true));
  }
}
