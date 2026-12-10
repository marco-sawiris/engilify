import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/library_screen.dart';
import 'package:engilify/screens/settings_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/screens/search_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/coptic_screens.dart';
import 'package:engilify/screens/daily_readings_screen.dart';
import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('sweep', (t) async {
    final screens = <String, Widget>{
      'home': const HomeScreen(),
      'bible': const BibleScreen(),
      'choice-ot': const ReaderChoiceScreen(ot: true),
      'choice-nt': const ReaderChoiceScreen(ot: false),
      'reader': const ReaderScreen(bookIndex: 41, chapter: 4),
      'agpeya-prime': EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-prime')),
      'agpeya-sext': EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-sext')),
      'library': const LibraryScreen(),
      'settings': const SettingsScreen(),
      'about': const AboutScreen(),
      'search': const SearchScreen(),
      'mangalia': const MangaliaScreen(),
      'plan': const PlanScreen(),
      'progress': const ProgressScreen(),
      'calendar': CopticCalendarScreen(today: DateTime(2026, 12, 4)),
      'synaxarium': SynaxariumScreen(date: DateTime(2026, 12, 4)),
      'daily': const DailyReadingsScreen(),
    };
    for (final size in [const Size(720, 1600), const Size(1080, 2400)]) {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = size.width == 1080 ? 2.625 : 2.0;
      for (final e in screens.entries.where((x) => ['home','reader','agpeya-prime','library','library-about','about'].contains(x.key))) {
        await t.pumpWidget(const SizedBox());
        await t.runAsync(() async { await t.pumpWidget(host(e.value)); await Future<void>.delayed(const Duration(milliseconds: 1200)); });
        await t.pump(const Duration(milliseconds: 400));
        final ex = t.takeException();
        final rects = <(String, Rect)>[];
        void walk(RenderObject r) {
          if (r is RenderParagraph) {
            final box = r;
            if (box.attached && box.hasSize) {
              final tl = box.localToGlobal(Offset.zero);
              final rc = tl & box.size;
              final s = box.text.toPlainText();
              if (s.trim().isNotEmpty && !s.startsWith('تعذر تشغيل') && !s.startsWith('video init') && rc.overlaps(Rect.fromLTWH(0, 0, t.view.physicalSize.width / t.view.devicePixelRatio, t.view.physicalSize.height / t.view.devicePixelRatio))) rects.add((s, rc));
            }
          }
          r.visitChildren(walk);
        }
        walk(t.binding.renderViews.first);
        final hits = <String>[];
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            final a = rects[i].$2, b = rects[j].$2;
            final ix = a.intersect(b);
            if (ix.width > 3 && ix.height > 4 && (ix.width * ix.height) > 30) {
              hits.add('${rects[i].$2} ${rects[j].$2} "${rects[i].$1.replaceAll('\n', ' ')}" x "${rects[j].$1.replaceAll('\n', ' ')}" ${ix.width.toStringAsFixed(0)}x${ix.height.toStringAsFixed(0)}');
            }
          }
        }
        print('SWEEP ${size.width.toInt()} ${e.key}: texts=${rects.length} overlaps=${hits.length} exc=${ex == null ? "none" : ex.toString().split("\n").first}');
        for (final h in hits.take(6)) { print('SWEEP   $h'); }
      }
    }
  });
}
