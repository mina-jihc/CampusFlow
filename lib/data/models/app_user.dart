import '../../core/utils/date_utils.dart';

enum UserRole { student, accountant, librarian, vicePrincipal }

enum ClearanceStatus { pending, approved }

class ClearanceCheckpoint {
  const ClearanceCheckpoint({
    required this.department,
    required this.status,
    required this.approvalMode,
    this.updatedAt,
    this.approvedByRole,
  });

  final String department;
  final ClearanceStatus status;
  final String approvalMode;
  final DateTime? updatedAt;
  final String? approvedByRole;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'department': department,
      'status': status.name,
      'approvalMode': approvalMode,
      'updatedAt': updatedAt == null ? null : toTimestamp(updatedAt!),
      'approvedByRole': approvedByRole,
    };
  }

  factory ClearanceCheckpoint.fromMap(String department, Map<String, dynamic> map) {
    return ClearanceCheckpoint(
      department: department,
      status: clearanceStatusFromKey(map['status'] as String? ?? 'pending'),
      approvalMode: map['approvalMode'] as String? ?? 'manual',
      updatedAt:
          map['updatedAt'] == null ? null : parseFirestoreDate(map['updatedAt']),
      approvedByRole: map['approvedByRole'] as String?,
    );
  }
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.institution,
    required this.avatar,
    required this.createdAt,
    required this.clearance,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String institution;
  final String avatar;
  final DateTime createdAt;
  final Map<String, ClearanceCheckpoint> clearance;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    UserRole? role,
    String? institution,
    String? avatar,
    DateTime? createdAt,
    Map<String, ClearanceCheckpoint>? clearance,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      institution: institution ?? this.institution,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      clearance: clearance ?? this.clearance,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.key,
      'institution': institution,
      'avatar': avatar,
      'createdAt': toTimestamp(createdAt),
      'clearance': clearance.map(
        (String key, ClearanceCheckpoint value) =>
            MapEntry<String, dynamic>(key, value.toMap()),
      ),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final rawClearance =
        (map['clearance'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final clearance = <String, ClearanceCheckpoint>{};
    for (final entry in defaultClearance().entries) {
      final current = rawClearance[entry.key] as Map<String, dynamic>?;
      clearance[entry.key] =
          current == null
              ? entry.value
              : ClearanceCheckpoint.fromMap(entry.key, current);
    }

    return AppUser(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: userRoleFromKey(map['role'] as String? ?? 'student'),
      institution: map['institution'] as String? ?? '',
      avatar: map['avatar'] as String? ?? '',
      createdAt: parseFirestoreDate(map['createdAt']),
      clearance: clearance,
    );
  }
}

Map<String, ClearanceCheckpoint> defaultClearance() {
  return <String, ClearanceCheckpoint>{
    'library': const ClearanceCheckpoint(
      department: 'library',
      status: ClearanceStatus.pending,
      approvalMode: 'manual',
    ),
    'accounting': const ClearanceCheckpoint(
      department: 'accounting',
      status: ClearanceStatus.pending,
      approvalMode: 'manual',
    ),
    'administration': const ClearanceCheckpoint(
      department: 'administration',
      status: ClearanceStatus.pending,
      approvalMode: 'manual',
    ),
  };
}

UserRole userRoleFromKey(String value) {
  return UserRole.values.firstWhere(
    (UserRole role) => role.key == value,
    orElse: () => UserRole.student,
  );
}

ClearanceStatus clearanceStatusFromKey(String value) {
  return ClearanceStatus.values.firstWhere(
    (ClearanceStatus status) => status.name == value,
    orElse: () => ClearanceStatus.pending,
  );
}

extension UserRoleX on UserRole {
  String get key {
    switch (this) {
      case UserRole.student:
        return 'student';
      case UserRole.accountant:
        return 'accountant';
      case UserRole.librarian:
        return 'librarian';
      case UserRole.vicePrincipal:
        return 'vice_principal';
    }
  }

  String get label {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.accountant:
        return 'Accountant';
      case UserRole.librarian:
        return 'Librarian';
      case UserRole.vicePrincipal:
        return 'Vice Principal';
    }
  }

  bool get isStaff => this != UserRole.student;

  String? get departmentKey {
    switch (this) {
      case UserRole.student:
        return null;
      case UserRole.accountant:
        return 'accounting';
      case UserRole.librarian:
        return 'library';
      case UserRole.vicePrincipal:
        return 'administration';
    }
  }
}

extension ClearanceStatusX on ClearanceStatus {
  String get label => this == ClearanceStatus.approved ? 'Approved' : 'Pending';
}
