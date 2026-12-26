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
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

const _which = String.fromEnvironment('WHICH', defaultValue: 'bible');
const _shot = String.fromEnvironment('SHOT', defaultValue: 'tap-bible');
const _y = int.fromEnvironment('TY', defaultValue: 430);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tap shot', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

    Widget page = const SizedBox();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    if (_which == 'bible') {
      final i = Bible.books.indexWhere((b) => b.name == 'مرقس');
      print('BOOK index $i');
      page = V3ReaderPage(bookIndex: i < 0 ? 0 : i, chapter: 1);
    } else {
      page = const V3AgpeyaReadPage(
          entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة');
    }

    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(page)));
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await t.tapAt(Offset(180, _y.toDouble()));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/$_shot.png').writeAsBytesSync(bd!.buffer.asUint8List());
    print('SHOT $_shot ok');
  });
}
