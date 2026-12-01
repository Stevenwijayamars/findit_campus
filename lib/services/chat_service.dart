import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String chatId(String reportId, String a, String b) {
    final sorted = [a, b]..sort();
    return '${reportId}_${sorted[0]}_${sorted[1]}';
  }

  Future<String> openChat({
    required ReportModel report,
    required String myUid,
    required String myName,
  }) async {
    final id = chatId(report.id, myUid, report.userId);
    await _db.collection('chats').doc(id).set({
      'participants': [myUid, report.userId],
      'reportId': report.id,
      'reportName': report.name,
      'names': {
        myUid: myName,
        report.userId: report.userName,
      },
    }, SetOptions(merge: true));
    return id;
  }

  Future<void> send(String chatId, String senderId, String text) async {
    final ref = _db.collection('chats').doc(chatId);
    final now = Timestamp.now();
    await ref.collection('messages').add({
      'senderId': senderId,
      'text': text,
      'time': now,
    });
    await ref.update({'lastMessage': text, 'lastTime': now});
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('time')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> chats(String uid) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots();
  }
}