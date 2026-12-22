import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/home_dir_e.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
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

  testWidgets('كل قسم بيفتح ويرجع للرئيسية', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(host(const HomeDirE()));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pump(const Duration(milliseconds: 200));

    Future<void> roundTrip(IconData icon, Type screen) async {
      expect(find.byType(HomeDirE), findsOneWidget);
      await tester.tap(find.byIcon(icon).first);
      await tester.runAsync(() async {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      expect(find.byType(screen), findsOneWidget, reason: 'فتح $screen');
      Navigator.of(tester.element(find.byType(screen))).pop();
      await tester.runAsync(() async {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      expect(find.byType(HomeDirE), findsOneWidget, reason: 'رجع من $screen');
    }

    await roundTrip(Icons.auto_stories_outlined, BibleScreen);
    await roundTrip(Icons.access_time_rounded, AgpeyaScreen);
    await roundTrip(Icons.menu_book_outlined, MangaliaScreen);
  });
}
