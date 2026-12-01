import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/report_model.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';
import '../services/chat_service.dart';
import '../utils/constants.dart';
import '../widgets/report_card.dart';
import 'chat_room_screen.dart';

class ReportDetailScreen extends StatelessWidget {
  final ReportModel report;
  const ReportDetailScreen({super.key, required this.report});

  Widget _info(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.navy),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Text(label, style: const TextStyle(color: AppColors.grey)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _openChat(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    try {
      final id = await ChatService().openChat(
        report: report,
        myUid: auth.uid,
        myName: auth.displayName,
      );
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            chatId: id,
            title: report.userName,
            reportName: report.name,
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka chat: $e')),
        );
      }
    }
  }

  Future<void> _markReturned(BuildContext context) async {
    await context
        .read<ReportProvider>()
        .updateStatus(report.id, AppData.statusReturned);
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Laporan ditandai selesai (barang dikembalikan)'),
        backgroundColor: AppColors.found,
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text('Laporan yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<ReportProvider>().delete(report.id);
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan berhasil dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isOwner = report.userId == auth.uid;
    final similar = context.read<ReportProvider>().similarTo(report);
    final secret = report.secretDetail;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ReportImage(base64Str: report.imageBase64, height: 240),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportBadge(report: report),
                const SizedBox(height: 8),
                Text(report.name,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
                const SizedBox(height: 10),
                _info(Icons.category_outlined, 'Kategori', report.category),
                _info(Icons.palette_outlined, 'Warna', report.color),
                _info(Icons.place_outlined, 'Lokasi', report.location),
                _info(Icons.event, 'Waktu',
                    DateFormat('dd MMM yyyy, HH:mm').format(report.date)),
                _info(Icons.person_outline, 'Pelapor', report.userName),
                _info(Icons.notes, 'Ciri-ciri', report.description),
                if (isOwner && secret != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.sky),
                    ),
                    child: Text('Detail rahasia (hanya Anda): $secret'),
                  ),
                ],
                const SizedBox(height: 18),
                if (isOwner) ...[
                  if (!report.isReturned)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.found),
                      onPressed: () => _markReturned(context),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Tandai Sudah Dikembalikan'),
                    ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.lost,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => _delete(context),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Laporan'),
                  ),
                ] else if (!report.isReturned)
                  ElevatedButton.icon(
                    onPressed: () => _openChat(context),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: Text(report.isLost
                        ? 'Saya Menemukan Barang Ini (Chat Pemilik)'
                        : 'Ini Barang Saya (Chat Penemu)'),
                  ),
                if (isOwner && similar.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text('Kemungkinan Cocok',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
          if (isOwner)
            for (final m in similar)
              ReportCard(
                report: m.other,
                score: m.score,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportDetailScreen(report: m.other),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}