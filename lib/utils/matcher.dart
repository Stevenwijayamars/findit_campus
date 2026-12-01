import '../models/report_model.dart';

class MatchResult {
  final ReportModel mine;
  final ReportModel other;
  final int score;

  const MatchResult(this.mine, this.other, this.score);
}

class Matcher {
  static Set<String> _tokens(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((e) => e.length > 2)
        .toSet();
  }

  static double _jaccard(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final inter = a.intersection(b).length;
    final union = a.union(b).length;
    return inter / union;
  }

  /// Skor kemiripan 0-100:
  /// kategori 30, warna 20, nama 20, deskripsi 10, lokasi 10, waktu 10
  static int score(ReportModel a, ReportModel b) {
    double total = 0;

    if (a.category == b.category) total += 30;
    if (a.color == b.color) total += 20;

    total += _jaccard(_tokens(a.name), _tokens(b.name)) * 20;
    total += _jaccard(
          _tokens('${a.name} ${a.description}'),
          _tokens('${b.name} ${b.description}'),
        ) *
        10;
    total += _jaccard(_tokens(a.location), _tokens(b.location)) * 10;

    final diffDays = a.date.difference(b.date).inDays.abs();
    if (diffDays <= 1) {
      total += 10;
    } else if (diffDays <= 3) {
      total += 7;
    } else if (diffDays <= 7) {
      total += 4;
    }

    return total.round().clamp(0, 100).toInt();
  }

  /// Cari laporan lawan jenis (hilang <-> temuan) yang masih open
  static List<MatchResult> findMatches(
    ReportModel r,
    List<ReportModel> all, {
    int minScore = 40,
  }) {
    final results = <MatchResult>[];
    for (final o in all) {
      if (o.type == r.type) continue;
      if (o.isReturned) continue;
      if (o.userId == r.userId) continue;
      final s = score(r, o);
      if (s >= minScore) {
        results.add(MatchResult(r, o, s));
      }
    }
    results.sort((x, y) => y.score.compareTo(x.score));
    return results;
  }
}