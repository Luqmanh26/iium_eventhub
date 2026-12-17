// Saves and loads events with shared_preferences — owned by Luqman (data layer)
// Core item 4: data survives an app restart.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';

class EventStorage {
  static const _key = 'events';

  // Returns null the very first time the app runs (nothing saved yet).
  Future<List<Event>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key); // the "sticky note", or null
    if (raw == null) return null;
    return (jsonDecode(raw) as List)
        .map((j) => Event.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  // Objects -> JSON text -> saved on the phone
  Future<void> save(List<Event> events) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(events.map((e) => e.toJson()).toList()),
    );
  }
}
