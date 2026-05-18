import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../models/college.dart';

class CollegeRepository {
  CollegeRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _colleges =>
      _firestore.collection('colleges');

  Future<void> seedColleges() async {
    try {
      final batch = _firestore.batch();
      for (final college in AppConstants.defaultColleges) {
        batch.set(_colleges.doc(college.id), college.toMap(), SetOptions(merge: true));
      }
      await batch.commit();
    } catch (_) {
      // Fallback list still powers selection when Firestore is unavailable.
    }
  }

  Future<List<College>> loadColleges() async {
    try {
      final snapshot = await _colleges.get();
      if (snapshot.docs.isEmpty) {
        await seedColleges();
        return AppConstants.defaultColleges;
      }
      final colleges =
          snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
                final data = doc.data();
                data.putIfAbsent('id', () => doc.id);
                return College.fromMap(data);
              })
              .toList()
            ..sort((College a, College b) => a.name.compareTo(b.name));
      return colleges;
    } catch (_) {
      return AppConstants.defaultColleges;
    }
  }
}
