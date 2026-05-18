import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/certificate_request.dart';

class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('requests');

  Stream<List<CertificateRequest>> watchStudentRequests(String studentId) {
    return _requests
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map(_mapAndSortRequests);
  }

  Stream<List<CertificateRequest>> watchInstitutionRequests(String institution) {
    return _requests
        .where('institution', isEqualTo: institution)
        .snapshots()
        .map(_mapAndSortRequests);
  }

  Future<void> createRequest({
    required String studentId,
    required String studentName,
    required String studentEmail,
    required String type,
    required String institution,
    String? note,
  }) async {
    final doc = _requests.doc();
    final request = CertificateRequest(
      id: doc.id,
      studentId: studentId,
      studentName: studentName,
      studentEmail: studentEmail,
      type: type,
      status: RequestStatus.requested,
      institution: institution,
      createdAt: DateTime.now(),
      note: note,
    );
    await doc.set(request.toMap());
  }

  Future<void> updateStatus({
    required String requestId,
    required RequestStatus status,
    required String handledByRole,
  }) async {
    await _requests.doc(requestId).update(<String, dynamic>{
      'status': status.name,
      'handledByRole': handledByRole,
    });
  }

  Future<void> deleteRequest(String requestId) async {
    await _requests.doc(requestId).delete();
  }

  List<CertificateRequest> _mapAndSortRequests(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final requests =
        snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final data = doc.data();
          data.putIfAbsent('id', () => doc.id);
          return CertificateRequest.fromMap(data);
        }).toList()
          ..sort(
            (CertificateRequest a, CertificateRequest b) =>
                b.createdAt.compareTo(a.createdAt),
          );
    return requests;
  }
}
