
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientSummaryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _summaries =>
      _db.collection('patient_summaries');

  // CREATE: Save a new summary
  Future<String> createSummary({
    required String patientId,
    required String summary,
  }) async {
    final doc = await _summaries.add({
      'patientId': patientId,
      'summary': summary,
      'status': 'reviewed',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // READ: Get summaries for a patient
  Stream<QuerySnapshot<Map<String, dynamic>>> getSummaries(
    String patientId,
  ) {
    return _summaries
        .where('patientId', isEqualTo: patientId)
        .snapshots();
  }

  // UPDATE: Edit an existing summary
  Future<void> updateSummary({
    required String summaryId,
    required String updatedText,
  }) async {
    await _summaries.doc(summaryId).update({
      'summary': updatedText,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE: Remove a summary
  Future<void> deleteSummary(String summaryId) async {
    await _summaries.doc(summaryId).delete();
  }
}
