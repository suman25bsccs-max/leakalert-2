import 'package:shared_preferences/shared_preferences.dart';

import '../models/leak_alert.dart';

class LeakAlertStorage {
  static const _storageKey = 'leak_alerts_v1';

  Future<List<LeakAlert>> loadAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      return LeakAlert.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAlerts(List<LeakAlert> alerts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, LeakAlert.encodeList(alerts));
  }
}
