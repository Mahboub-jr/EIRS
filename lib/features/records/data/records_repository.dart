import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/incident_record.dart';

class RecordsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // READ (STREAM)
  Stream<List<IncidentRecord>> watchUserRecords(String userId) {
    return _firestore
        .collection("incidents")
        .where("reporterId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncidentRecord.fromFirestore(doc))
            .toList());
  }

  // READ (FUTURE - Fallback)
  Future<List<IncidentRecord>> fetchUserRecords(String userId) async {
    final snapshot = await _firestore
        .collection("incidents")
        .where("reporterId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .get();

    return snapshot.docs.map((doc) => IncidentRecord.fromFirestore(doc)).toList();
  }

  // WRITE (called from Report submit - although usually done via provider directly)
  Future<void> addRecord(IncidentRecord record) async {
    // This is mostly handled by SubmitIncidentNotifier in providers.dart
  }
}
