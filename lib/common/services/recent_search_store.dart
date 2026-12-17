import 'package:shared_preferences/shared_preferences.dart';

/// Recent search keywords kept on the device (newest first, max 10,
/// case-insensitive de-duplication). Uses shared_preferences, which the app
/// already uses for the theme mode.
class RecentSearchStore {
  static const String _key = 'RECENT_SEARCHES';
  static const int maxItems = 10;

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<List<String>> add(String keyword) async {
    final value = keyword.trim();
    final current = await load();
    if (value.isEmpty) return current;
    current.removeWhere((e) => e.toLowerCase() == value.toLowerCase());
    current.insert(0, value);
    final next = current.take(maxItems).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next);
    return next;
  }

  static Future<List<String>> remove(String keyword) async {
    final current = await load();
    current.removeWhere((e) => e.toLowerCase() == keyword.toLowerCase());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, current);
    return current;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
