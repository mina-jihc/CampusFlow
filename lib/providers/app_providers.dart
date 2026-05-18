import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_notification.dart';
import '../data/models/app_user.dart';
import '../data/models/certificate_request.dart';
import '../data/models/college.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/college_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/request_repository.dart';
import '../data/repositories/user_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((Ref ref) {
  return AuthRepository();
});

final collegeRepositoryProvider = Provider<CollegeRepository>((Ref ref) {
  return CollegeRepository();
});

final userRepositoryProvider = Provider<UserRepository>((Ref ref) {
  return UserRepository();
});

final requestRepositoryProvider = Provider<RequestRepository>((Ref ref) {
  return RequestRepository();
});

final notificationRepositoryProvider = Provider<NotificationRepository>((Ref ref) {
  return NotificationRepository();
});

final selectedCollegeProvider = StateProvider<College?>((Ref ref) => null);

final collegesProvider = FutureProvider<List<College>>((Ref ref) async {
  return ref.read(collegeRepositoryProvider).loadColleges();
});

final authStateChangesProvider = StreamProvider<User?>((Ref ref) {
  return ref.read(authRepositoryProvider).authStateChanges();
});

final currentUserProfileProvider =
    StreamProvider.family<AppUser?, String>((Ref ref, String uid) {
      return ref.read(userRepositoryProvider).watchUser(uid);
    });

final studentRequestsProvider =
    StreamProvider.family<List<CertificateRequest>, String>((
      Ref ref,
      String studentId,
    ) {
      return ref.read(requestRepositoryProvider).watchStudentRequests(studentId);
    });

final institutionRequestsProvider =
    StreamProvider.family<List<CertificateRequest>, String>((
      Ref ref,
      String institution,
    ) {
      return ref
          .read(requestRepositoryProvider)
          .watchInstitutionRequests(institution);
    });

final notificationsProvider =
    StreamProvider.family<List<AppNotification>, String>((
      Ref ref,
      String userId,
    ) {
      return ref
          .read(notificationRepositoryProvider)
          .watchUserNotifications(userId);
    });

final studentsProvider = StreamProvider.family<List<AppUser>, String>((
  Ref ref,
  String institution,
) {
  return ref.read(userRepositoryProvider).watchStudents(institution);
});
