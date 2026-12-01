import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart' show arNum;
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'final_test.dart' show loadCairo, host;
import 'dart:io';

const bgBase = Color(0xFF080D17), surf = Color(0xFF111B2A), surfEl = Color(0xFF182438), border = Color(0xFF26354A);
const tPri = Color(0xFFF1F5FB), tSec = Color(0xFFA5B4C7), tMut = Color(0xFF73849A), acc = Color(0xFF42C5E8);

Widget card(IconData ic, String title, String sub, String meta) => Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surf, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Row(children: [
        Container(width: 56, height: 56, decoration: BoxDecoration(color: surfEl, borderRadius: BorderRadius.circular(14)), child: Icon(ic, color: acc, size: 28)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: tPri, fontSize: 18, fontWeight: FontWeight.w700, height: 1.5)),
            Text(sub, style: const TextStyle(color: tSec, fontSize: 13, height: 1.55)),
            const SizedBox(height: 4),
            Text(meta, style: const TextStyle(color: tMut, fontSize: 12)),
          ]),
        ),
        const Icon(Icons.chevron_left, color: tMut, size: 24),
      ]),
    );

Widget afterHome() => Scaffold(
      backgroundColor: bgBase,
      bottomNavigationBar: Container(
        height: 76, decoration: const BoxDecoration(color: surf, border: Border(top: BorderSide(color: border))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          for (final e in [[Icons.home_rounded, 'الرئيسية', true], [Icons.menu_book_rounded, 'الكتاب', false], [Icons.auto_stories_rounded, 'الأجبية', false], [Icons.music_note_rounded, 'التسبحة', false], [Icons.more_horiz_rounded, 'المزيد', false]])
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(e[0] as IconData, color: e[2] as bool ? acc : tMut, size: 24),
              Text(e[1] as String, style: TextStyle(color: e[2] as bool ? acc : tMut, fontSize: 11.5, fontWeight: FontWeight.w500)),
            ]),
        ]),
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 24), children: [
          const Text('Engilify', style: TextStyle(color: tPri, fontSize: 30, fontWeight: FontWeight.w700, height: 1.3)),
          const Text('بدل ما تسمع سبوتيفاي اسمع الانجيل', style: TextStyle(color: tSec, fontSize: 15, height: 1.65)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: surf, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('آية اليوم', style: TextStyle(color: acc, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(Bible.books[Bible.indexOfBook('يوحنا')].chapters[2][15], style: const TextStyle(fontFamily: 'Naskh', color: tPri, fontSize: 19, height: 1.9)),
              const SizedBox(height: 6),
              const Text('يوحنا ٣:١٦', style: TextStyle(color: tMut, fontSize: 12.5)),
            ]),
          ),
          const SizedBox(height: 28),
          const Text('كمّل من حيث وقفت', style: TextStyle(color: tPri, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: surfEl, borderRadius: BorderRadius.circular(16), border: Border.all(color: acc)),
            child: const Row(children: [
              Icon(Icons.play_circle_outline, color: acc, size: 28), SizedBox(width: 14),
              Expanded(child: Text('يوحنا ١', style: TextStyle(color: tPri, fontSize: 16, fontWeight: FontWeight.w600))),
              Icon(Icons.chevron_left, color: acc),
            ]),
          ),
          const SizedBox(height: 28),
          card(Icons.menu_book_rounded, 'الكتاب المقدس', 'اقرأ الأسفار المقدسة وتصفح الأصحاحات', '٦٦ سفرًا'),
          const SizedBox(height: 12),
          card(Icons.auto_stories_rounded, 'المنجلية', 'الأجبية والقطمارس والخولاجي', 'صلوات الكنيسة'),
        ]),
      ),
    );

Widget afterReader() {
  final book = Bible.books[Bible.indexOfBook('يوحنا')];
  final vs = book.chapters[0];
  return Scaffold(
    backgroundColor: bgBase,
    body: SafeArea(
      child: Column(children: [
        Container(
          height: 64, padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          child: const Row(children: [
            Icon(Icons.chevron_right, color: tPri, size: 24), SizedBox(width: 12),
            Expanded(child: Text('يوحنا ١', style: TextStyle(color: tPri, fontSize: 22, fontWeight: FontWeight.w700))),
            Icon(Icons.bookmark_border, color: tPri, size: 24), SizedBox(width: 12),
            Icon(Icons.text_fields, color: tPri, size: 24), SizedBox(width: 12),
            Icon(Icons.tune, color: tPri, size: 24),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 16, 22, 24), children: [
            for (var i = 0; i < 9; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 30, child: Padding(padding: const EdgeInsets.only(top: 12), child: Text(arNum(i + 1), style: const TextStyle(color: tMut, fontSize: 12.5)))),
                  Expanded(child: Text(vs[i], style: const TextStyle(fontFamily: 'Naskh', color: tPri, fontSize: 22, height: 1.9, fontWeight: FontWeight.w400))),
                ]),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 13), alignment: Alignment.center,
              decoration: BoxDecoration(color: acc, borderRadius: BorderRadius.circular(14)),
              child: const Text('التالي: الإصحاح ٢', style: TextStyle(color: bgBase, fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ]),
    ),
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    final d = await File('test/design/NotoNaskhArabic-Regular.ttf').readAsBytes();
    await (FontLoader('Naskh')..addFont(Future.value(ByteData.view(d.buffer)))).load();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('design', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    Future<void> shot(Widget w, String n, {String bg = 'v-fire'}) async {
      AppState.bgId.value = bg;
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('design/$n.png'));
    }
    await shot(const HomeScreen(), 'before-home', bg: 'ph-sanctuary');
    await shot(afterHome(), 'after-home');
    await shot(const ReaderScreen(bookIndex: 42, chapter: 1), 'before-reader', bg: 'ph-sanctuary');
    await shot(afterReader(), 'after-reader');
  });
}
