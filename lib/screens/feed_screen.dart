import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';
import '../utils/constants.dart';
import '../widgets/report_card.dart';
import 'report_detail_screen.dart';
import 'report_form_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  void _openForm(BuildContext context, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReportFormScreen(type: type)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<ReportProvider>();
    final list = rp.filtered;

    Widget body;
    if (rp.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (rp.error != null) {
      body = Center(child: Text('Gagal memuat data:\n${rp.error}'));
    } else if (list.isEmpty) {
      body = const Center(child: Text('Belum ada laporan yang sesuai'));
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final r = list[i];
          return ReportCard(
            report: r,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ReportDetailScreen(report: r)),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('FindIt Campus')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lost),
                    onPressed: () => _openForm(context, AppData.typeLost),
                    icon: const Icon(Icons.search_off),
                    label: const Text('Lapor Hilang'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.found),
                    onPressed: () => _openForm(context, AppData.typeFound),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('Lapor Temuan'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: rp.setQuery,
              decoration: const InputDecoration(
                hintText: 'Cari nama, warna, lokasi...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                for (final t in const [
                  ['Semua', 'all'],
                  ['Hilang', 'lost'],
                  ['Temuan', 'found'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t[0]),
                      selected: rp.typeFilter == t[1],
                      onSelected: (_) => rp.setType(t[1]),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: DropdownButtonFormField<String>(
              value: rp.categoryFilter,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: ['Semua', ...AppData.categories]
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) rp.setCategory(v);
              },
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}