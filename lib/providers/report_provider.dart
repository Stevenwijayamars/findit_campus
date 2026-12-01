import 'dart:async';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';
import '../utils/matcher.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _service = ReportService();
  StreamSubscription<List<ReportModel>>? _sub;

  List<ReportModel> _all = [];
  bool _loading = true;
  String? _error;

  String _query = '';
  String _typeFilter = 'all';
  String _categoryFilter = 'Semua';

  bool get loading => _loading;
  String? get error => _error;
  String get typeFilter => _typeFilter;
  String get categoryFilter => _categoryFilter;
  List<ReportModel> get all => _all;

  void startListening() {
    if (_sub != null) return;
    _loading = true;
    _sub = _service.streamReports().listen(
      (data) {
        _all = data;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _sub?.cancel();
    _sub = null;
    _all = [];
    _query = '';
    _typeFilter = 'all';
    _categoryFilter = 'Semua';
    _loading = true;
    notifyListeners();
  }

  void setQuery(String v) {
    _query = v.trim();
    notifyListeners();
  }

  void setType(String v) {
    _typeFilter = v;
    notifyListeners();
  }

  void setCategory(String v) {
    _categoryFilter = v;
    notifyListeners();
  }

  /// Logika bisnis: filter + pencarian
  List<ReportModel> get filtered {
    final q = _query.toLowerCase();
    return _all.where((r) {
      if (_typeFilter != 'all' && r.type != _typeFilter) return false;
      if (_categoryFilter != 'Semua' && r.category != _categoryFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay =
            '${r.name} ${r.category} ${r.color} ${r.location} ${r.description}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  List<ReportModel> reportsOf(String uid) {
    return _all.where((r) => r.userId == uid).toList();
  }

  /// Semua kecocokan untuk laporan milik user yang masih open
  List<MatchResult> matchesFor(String uid) {
    final results = <MatchResult>[];
    for (final mine in reportsOf(uid)) {
      if (mine.isReturned) continue;
      results.addAll(Matcher.findMatches(mine, _all));
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  List<MatchResult> similarTo(ReportModel r) {
    return Matcher.findMatches(r, _all);
  }

  Future<void> add(ReportModel r) => _service.add(r);
  Future<void> updateStatus(String id, String status) =>
      _service.updateStatus(id, status);
  Future<void> delete(String id) => _service.delete(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}