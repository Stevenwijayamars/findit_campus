import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String type; // 'lost' atau 'found'
  final String name;
  final String category;
  final String color;
  final String description;
  final String location;
  final DateTime date;
  final String? imageBase64; // nullable (null-safety)
  final String? secretDetail; // nullable, hanya tampil ke pembuat laporan
  final String userId;
  final String userName;
  final String status; // 'open' atau 'returned'
  final DateTime createdAt;

  const ReportModel({
    required this.id,
    required this.type,
    required this.name,
    required this.category,
    required this.color,
    required this.description,
    required this.location,
    required this.date,
    this.imageBase64,
    this.secretDetail,
    required this.userId,
    required this.userName,
    required this.status,
    required this.createdAt,
  });

  bool get isLost => type == 'lost';
  bool get isReturned => status == 'returned';

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'name': name,
      'category': category,
      'color': color,
      'description': description,
      'location': location,
      'date': Timestamp.fromDate(date),
      'imageBase64': imageBase64,
      'secretDetail': secretDetail,
      'userId': userId,
      'userName': userName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReportModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ReportModel(
      id: doc.id,
      type: (d['type'] ?? 'lost') as String,
      name: (d['name'] ?? '') as String,
      category: (d['category'] ?? 'Lainnya') as String,
      color: (d['color'] ?? 'Lainnya') as String,
      description: (d['description'] ?? '') as String,
      location: (d['location'] ?? '') as String,
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageBase64: d['imageBase64'] as String?,
      secretDetail: d['secretDetail'] as String?,
      userId: (d['userId'] ?? '') as String,
      userName: (d['userName'] ?? 'Pengguna') as String,
      status: (d['status'] ?? 'open') as String,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}