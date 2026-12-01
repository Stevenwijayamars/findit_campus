import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime time;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.time,
  });

  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ChatMessage(
      id: doc.id,
      senderId: (d['senderId'] ?? '') as String,
      text: (d['text'] ?? '') as String,
      time: (d['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class ChatSummary {
  final String id;
  final String reportName;
  final String lastMessage;
  final DateTime? lastTime;
  final Map<String, String> names;

  const ChatSummary({
    required this.id,
    required this.reportName,
    required this.lastMessage,
    required this.lastTime,
    required this.names,
  });

  factory ChatSummary.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ChatSummary(
      id: doc.id,
      reportName: (d['reportName'] ?? '') as String,
      lastMessage: (d['lastMessage'] ?? '') as String,
      lastTime: (d['lastTime'] as Timestamp?)?.toDate(),
      names: Map<String, String>.from((d['names'] ?? {}) as Map),
    );
  }

  String otherName(String myUid) {
    for (final e in names.entries) {
      if (e.key != myUid) return e.value;
    }
    return 'Pengguna';
  }
}