import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

class ReportService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('reports');

  Stream<List<ReportModel>> streamReports() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReportModel.fromDoc(d)).toList());
  }

  Future<void> add(ReportModel report) async {
    await _col.add(report.toMap());
  }

  Future<void> updateStatus(String id, String status) async {
    await _col.doc(id).update({'status': status});
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}