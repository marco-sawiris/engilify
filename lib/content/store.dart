import '../app_state.dart';

/// حفظ محلي (أوفلاين): آخر عنصر اتفتح، علامات، تقدم. بيستخدم SharedPreferences الموجودة.
class ContentStore {
  static String? lastEntry(String moduleId) => AppState.prefs.getString('c_last_$moduleId');
  static Future<void> setLast(String moduleId, String entryId) => AppState.prefs.setString('c_last_$moduleId', entryId);

  static Set<String> bookmarks() => (AppState.prefs.getStringList('c_marks') ?? const []).toSet();
  static bool isMarked(String id) => bookmarks().contains(id);
  static Future<void> toggleMark(String id) {
    final s = bookmarks();
    s.contains(id) ? s.remove(id) : s.add(id);
    return AppState.prefs.setStringList('c_marks', s.toList());
  }

  static double progress(String entryId) => AppState.prefs.getDouble('c_prog_$entryId') ?? 0;
  static Future<void> setProgress(String entryId, double v) => AppState.prefs.setDouble('c_prog_$entryId', v);
}
