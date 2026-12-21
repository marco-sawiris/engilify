import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart' show ContentRegistry;
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> boot(WidgetTester t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
  }

  Future<void> shoot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  void fakePlaying() {
    final p = AgpeyaPlayer.instance;
    p.url.value = 'https://engilify-agpeya.pages.dev/barsoum/02.opus';
    p.entryId.value = 'agpeya-terce';
    p.title.value = 'صلاة الساعة الثالثة';
    p.readerName = 'برسوم القمص إسحق';
    p.duration.value = const Duration(minutes: 60);
    p.position.value = const Duration(minutes: 7, seconds: 12);
    p.playing.value = true;
  }

  for (final e in <String, Widget Function()>{
    'home': () => const V3HomePage(),
    'agpeya': () => const V3AgpeyaPage(),
    'books': () => const V3BooksPage(),
    'psalmody': () => V3ModulePage(
        module: ContentRegistry.modules.firstWhere((m) => m.id == 'psalmody')),
    'khoulagy': () => V3ModulePage(
        module: ContentRegistry.modules.firstWhere((m) => m.id == 'khoulagy')),
  }.entries) {
    testWidgets('mini-${e.key}', (t) async {
      await boot(t);
      fakePlaying();
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(e.value())));
      await t.pump(const Duration(milliseconds: 200));
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      for (var i = 0; i < 18; i++) { await t.pump(const Duration(milliseconds: 90)); }
      await shoot(t, key, 'mini-${e.key}.png');
    });
  }
}
