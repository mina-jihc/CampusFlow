import '../../core/utils/date_utils.dart';

enum RequestStatus { requested, accepted, declined }

class CertificateRequest {
  const CertificateRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.type,
    required this.status,
    required this.institution,
    required this.createdAt,
    this.note,
    this.handledByRole,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String type;
  final RequestStatus status;
  final String institution;
  final DateTime createdAt;
  final String? note;
  final String? handledByRole;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'type': type,
      'status': status.name,
      'institution': institution,
      'createdAt': toTimestamp(createdAt),
      'note': note,
      'handledByRole': handledByRole,
    };
  }

  factory CertificateRequest.fromMap(Map<String, dynamic> map) {
    return CertificateRequest(
      id: map['id'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      studentEmail: map['studentEmail'] as String? ?? '',
      type: map['type'] as String? ?? '',
      status: requestStatusFromKey(map['status'] as String? ?? 'requested'),
      institution: map['institution'] as String? ?? '',
      createdAt: parseFirestoreDate(map['createdAt']),
      note: map['note'] as String?,
      handledByRole: map['handledByRole'] as String?,
    );
  }
}

RequestStatus requestStatusFromKey(String value) {
  return RequestStatus.values.firstWhere(
    (RequestStatus status) => status.name == value,
    orElse: () => RequestStatus.requested,
  );
}

extension RequestStatusX on RequestStatus {
  String get label {
    switch (this) {
      case RequestStatus.requested:
        return 'Requested';
      case RequestStatus.accepted:
        return 'Accepted';
      case RequestStatus.declined:
        return 'Declined';
    }
  }
}
