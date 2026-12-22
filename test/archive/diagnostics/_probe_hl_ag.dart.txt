import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/hosted_audio.dart' show agpeyaUrlFor, kAgpeyaReaderSlug;
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('agpeya-hl', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({'sync_hl': 2});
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
    await t.runAsync(() async { AppState.setBg('c-navy2'); });
    final hour = ContentRegistry.byId('agpeya').entries.first;
    final reader = kAgpeyaReaderSlug.keys.first;
    final url = agpeyaUrlFor(reader, hour.id);
    print('URL=$url');
    AgpeyaPlayer.instance.readerName = reader;
    AgpeyaPlayer.instance.url.value = url;
    AgpeyaPlayer.instance.entryId.value = hour.id;
    AgpeyaPlayer.instance.duration.value = const Duration(minutes: 40);
    AgpeyaPlayer.instance.position.value = const Duration(seconds: 8);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(V3AgpeyaReadPage(entryId: hour.id, title: hour.title))));
    for (var i = 0; i < 30; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    for (var i = 0; i < 30; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/agpeya-hl.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT agpeya-hl.png');
  });
}
