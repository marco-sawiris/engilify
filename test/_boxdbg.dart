import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/word_box.dart';
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

void main() {
  final raw = jsonDecode(File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
  final prefs = {'bg_v3': 'c-white', 'bible_voice': 'د.عادل نصحي', 'sync_style': 1};
  testWidgets('dbg', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    tester_view(t);
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      print('ERR: $s');
    };
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues(prefs);
      await AppState.init();
      AppState.setDisplayMode(0);
      await Bible.load();
    });
    for (final ms in [16700, 16000, 14000]) {
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = ms;
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 8)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2000)));
      await t.pump(const Duration(milliseconds: 200));
      final boxes = find.byType(V3WordBox);
      print('--- ms=$ms boxes=${boxes.evaluate().length}');
      for (final e in boxes.evaluate()) {
        final w = e.widget as V3WordBox;
        final parts = w.text.split(' ');
        final r = V3WordBox.wordRange(w.text, w.word)!;
        print('word#${w.word} = "${parts[w.word]}" len=${parts[w.word].length} '
            'words=${parts.length} range=$r sub="${w.text.substring(r.$1, r.$2)}"');
        // codepoints of the word
        print('  cps=${parts[w.word].runes.map((x) => x.toRadixString(16)).join(",")}');
        print('  before="${w.text.substring((r.$1 - 6).clamp(0, w.text.length), r.$1).replaceAll(" ", "·")}" '
            'after="${w.text.substring(r.$2, (r.$2 + 6).clamp(0, w.text.length)).replaceAll(" ", "·")}"');
        final sp = w.span.toPlainText();
        print('  spanLen=${sp.length} textLen=${w.text.length} same=${sp == w.text}');
        print('  spanSub="${sp.substring((r.$1 - 4).clamp(0, sp.length), (r.$2 + 4).clamp(0, sp.length)).replaceAll(" ", "·")}"');
        if (sp != w.text) {
          print('  spanWords=${sp.split(" ").length}');
          print('  span="${sp.replaceAll(" ", "·")}"');
        }
        final size = (e.renderObject as RenderBox).size;
        print('  boxSize=$size');
        final tp = TextPainter(
          text: w.span,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.start,
          textWidthBasis: TextWidthBasis.parent,
        )..layout(maxWidth: size.width);
        final bs = tp.getBoxesForSelection(TextSelection(baseOffset: r.$1, extentOffset: r.$2),
            boxWidthStyle: ui.BoxWidthStyle.tight);
        for (final b in bs) {
          print('  box ${b.left.toStringAsFixed(1)},${b.top.toStringAsFixed(1)} '
              '${b.right.toStringAsFixed(1)},${b.bottom.toStringAsFixed(1)}');
        }
        for (var i = r.$1; i < r.$2; i++) {
          final cb = tp.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1),
              boxWidthStyle: ui.BoxWidthStyle.tight);
          final cx = w.text.codeUnitAt(i).toRadixString(16);
          print('    char $i u+$cx -> ${cb.map((b) => "${b.left.toStringAsFixed(1)}..${b.right.toStringAsFixed(1)}").join(" | ")}');
        }
        final alone = TextPainter(
          text: TextSpan(text: w.text.substring(r.$1, r.$2), style: w.span.style),
          textDirection: TextDirection.rtl,
        )..layout();
        print('  standalone word width=${alone.width.toStringAsFixed(1)}');
        // first/last char boxes
        final f = tp.getBoxesForSelection(TextSelection(baseOffset: r.$1, extentOffset: r.$1 + 1),
            boxWidthStyle: ui.BoxWidthStyle.tight);
        final l = tp.getBoxesForSelection(TextSelection(baseOffset: r.$2 - 1, extentOffset: r.$2),
            boxWidthStyle: ui.BoxWidthStyle.tight);
        if (f.isNotEmpty) print('  firstChar ${f.first.left.toStringAsFixed(1)}..${f.first.right.toStringAsFixed(1)}');
        if (l.isNotEmpty) print('  lastChar  ${l.first.left.toStringAsFixed(1)}..${l.first.right.toStringAsFixed(1)}');
        final lines = tp.computeLineMetrics();
        print('  lines=${lines.length} w=${lines.map((x) => x.width.toStringAsFixed(0)).join(",")}');
      }
    }
    V3ReaderPage.debugTimings = null;
    V3ReaderPage.debugPlayMs = null;
    FlutterError.onError = prev;
  });
}
