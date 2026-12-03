import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';

void main() {
  test('Mark real timings bundled and wired', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    await Bible.load();
    final out = StringBuffer();
    for (var c = 1; c <= 16; c++) {
      final ts = tracks.where((t) => t.chapter == c && t.bookIndex == 40 && t.syncKey != null).toList();
      final key = 'barsoum-mark$c';
      final tm = AppState.timings[key];
      final verses = Bible.books[40].chapters[c - 1].length;
      var mono = true;
      for (var i = 1; i < (tm?.length ?? 0); i++) { if (tm![i] < tm[i - 1]) mono = false; }
      out.writeln('Mark $c tracksWithSyncKey=${ts.length} key=${ts.isEmpty ? '-' : ts.first.syncKey} timings=${tm?.length} verses=$verses match=${tm?.length == verses} monotonic=$mono');
    }
    final nasshi = tracks.where((t) => t.bookIndex == 40 && t.chapter == 2).map((t) => '${t.id}:${t.syncKey}').toList();
    final mat = tracks.where((t) => t.bookIndex == 39 && t.chapter == 1).map((t) => '${t.id}:${t.syncKey}').toList();
    out.writeln('Mark2 all tracks: $nasshi');
    out.writeln('Matthew1 tracks: $mat');
    // ignore: avoid_print
    print(out);
  });
}
