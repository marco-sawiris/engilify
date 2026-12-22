import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/splash_photo.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('splash photo variants', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> shot(String slug, SplashPhoto screen) async {
      final f = File('/downloads/lit3-$slug.png');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(SplashPhoto(
          image: FileImage(f),
          scrimTop: screen.scrimTop,
          nameTop: screen.nameTop,
          taglineTop: screen.taglineTop,
          progressTop: screen.progressTop,
          accent: screen.accent,
        )));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashphoto/$slug.png'));
    }

    await shot('a', const SplashPhoto(
      image: AssetImage('x'),
      scrimTop: 0.70,
      nameTop: 0.735,
      taglineTop: 0.800,
      progressTop: 0.930,
      accent: Color(0xFF20C7E8),
    ));
    await shot('b3', const SplashPhoto(
      image: AssetImage('x'),
      scrimTop: 0.60,
      nameTop: 0.660,
      taglineTop: 0.726,
      progressTop: 0.905,
      accent: Color(0xFF7FD8FF),
    ));
    await shot('b2', const SplashPhoto(
      image: AssetImage('x'),
      scrimTop: 0.62,
      nameTop: 0.705,
      taglineTop: 0.772,
      progressTop: 0.930,
      accent: Color(0xFF7FD8FF),
    ));
    await shot('b', const SplashPhoto(
      image: AssetImage('x'),
      scrimTop: 0.755,
      nameTop: 0.782,
      taglineTop: 0.845,
      progressTop: 0.945,
      accent: Color(0xFF7FD8FF),
    ));
  });
}
