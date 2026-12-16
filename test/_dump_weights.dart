import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'final_test.dart' show loadCairo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('dump weights', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      final secs = (await AgpeyaContent.sections('agpeya-sext'))!;
      final per = AgpeyaSentenceBlocks.perSection(secs);
      final ar = RegExp(r'[\u0621-\u064A]');
      final out = <String, dynamic>{
        'counts': [for (final s in per) s.length],
        'weights': [for (final s in per) [for (final t in s) ar.allMatches(t).length + 6]],
        'titles': [for (final x in secs) x.title],
        'texts': [for (final s in per) s],
      };
      File('/tmp/weights.json').writeAsStringSync(jsonEncode(out));
      debugPrint('WROTE ${out['counts']}');
    });
  });
}
