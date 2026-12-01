import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';
import '../utils/constants.dart';
import '../widgets/report_card.dart';
import 'report_detail_screen.dart';

class MatchScreen extends StatelessWidget {
  const MatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    final matches = context.watch<ReportProvider>().matchesFor(uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Rekomendasi Cocok')),
      body: matches.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada kecocokan.\nBuat laporan hilang/temuan, sistem akan mencocokkan otomatis dengan laporan pengguna lain.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: matches.length,
              itemBuilder: (context, i) {
                final m = matches[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
                      child: Text(
                        'Cocok dengan laporan Anda: ${m.mine.name}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.navy,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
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
                );
              },
            ),
    );
  }
}