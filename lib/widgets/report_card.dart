import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report_model.dart';
import '../utils/constants.dart';

class ReportImage extends StatelessWidget {
  final String? base64Str;
  final double? height;
  final BoxFit fit;

  const ReportImage({
    super.key,
    required this.base64Str,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final data = base64Str;
    if (data == null || data.isEmpty) {
      return Container(
        height: height,
        width: double.infinity,
        color: AppColors.sky,
        child: const Icon(Icons.image_not_supported_outlined,
            color: Colors.white, size: 36),
      );
    }
    return Image.memory(
      base64Decode(data),
      height: height,
      width: double.infinity,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        color: AppColors.sky,
        child: const Icon(Icons.broken_image, color: Colors.white),
      ),
    );
  }
}

class ReportBadge extends StatelessWidget {
  final ReportModel report;
  const ReportBadge({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    if (report.isReturned) {
      label = 'SELESAI';
      color = AppColors.grey;
    } else if (report.isLost) {
      label = 'HILANG';
      color = AppColors.lost;
    } else {
      label = 'TEMUAN';
      color = AppColors.found;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onTap;
  final int? score;

  const ReportCard({
    super.key,
    required this.report,
    required this.onTap,
    this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 112,
          child: Row(
            children: [
              SizedBox(
                width: 108,
                height: 112,
                child: ReportImage(base64Str: report.imageBase64, height: 112),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          ReportBadge(report: report),
                          if (score != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.sky,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Cocok $score%',
                                style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.dark),
                      ),
                      Text(
                        '${report.category} • ${report.color}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.grey),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place,
                              size: 14, color: AppColors.navy),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              report.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        DateFormat('dd MMM yyyy, HH:mm').format(report.date),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}