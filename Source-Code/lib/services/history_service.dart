import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_entry.dart';

/// Offline-first persistence for recent plant searches and scan results.
class HistoryService {
  const HistoryService();

  static const String historyKey = 'plant_check_history';
  static const int maxEntries = 30;

  Future<List<HistoryEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(historyKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<HistoryEntry>> addEntry(HistoryEntry entry) async {
    final current = await loadHistory();
    final updated = [entry, ...current].take(maxEntries).toList(growable: false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      historyKey,
      jsonEncode(updated.map((e) => e.toJson()).toList(growable: false)),
    );
    return updated;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(historyKey);
  }
}
