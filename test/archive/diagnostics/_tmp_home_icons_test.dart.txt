import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/home_dir_e.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    final d = await File('test/design/NotoNaskhArabic-Regular.ttf').readAsBytes();
    await (FontLoader('Naskh')..addFont(Future.value(ByteData.view(d.buffer)))).load();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('home e with icon candidates', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(String slug) async {
      final f = File('/tmp/bgdraw/$slug.jpg');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(HomeDirE(background: FileImage(f))));
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('homeicons/$slug.png'));
    }

    for (final s in ['d1-cross', 'd2-arches', 'd3-candle']) {
      await shot(s);
    }
  });
}
