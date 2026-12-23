// رندر إثبات: التلوين كلمة-كلمة في شاشة قراءة الأجبية (كلمة واحدة متلوّنة
// بتتحرك مع موضع الصوت).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester t, String name,
      {required int seconds, required int section}) async {
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR $name: ${d.exception}');
    };
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      final hour = ContentRegistry.byId('agpeya').entries.first;
      final reader = kAgpeyaReaderSlug.keys.first;
      AgpeyaPlayer.instance.readerName = reader;
      AgpeyaPlayer.instance.url.value = agpeyaUrlFor(reader, hour.id);
      AgpeyaPlayer.instance.entryId.value = hour.id;
      AgpeyaPlayer.instance.duration.value = const Duration(minutes: 40);
      AgpeyaPlayer.instance.position.value = Duration(seconds: seconds);
      AppState.prefs.setInt('agpeya_read__${hour.id}', section);
    });
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3AgpeyaReadPage(
            entryId: 'agpeya-prime', title: 'صلاة باكر'))));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    t.takeException();
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT $name.png');
  }

  testWidgets('hl1', (t) async => shoot(t, 'hl-1', seconds: 60, section: 3));
  testWidgets('hl2', (t) async => shoot(t, 'hl-2', seconds: 100, section: 3));
}
