import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meeting.dart';

class MeetingStorage {
  static const _storageKey = 'saved_meetings';

  static Future<List<Meeting>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Meeting.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(List<Meeting> meetings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(meetings.map((m) => m.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}