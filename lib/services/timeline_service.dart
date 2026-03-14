import 'dart:convert';
import 'package:flutter/services.dart';

class TimelineService {
  static List<Map<String, dynamic>>? _cachedTimeline;

  static Future<List<Map<String, dynamic>>> loadTimeline() async {
    // Return cached if already loaded (FAST!)
    if (_cachedTimeline != null) return _cachedTimeline!;

    final jsonString = await rootBundle.loadString('assets/synthetic_day.json');
    final List<dynamic> data = json.decode(jsonString);

    _cachedTimeline = data.cast<Map<String, dynamic>>();
    return _cachedTimeline!;
  }
}
