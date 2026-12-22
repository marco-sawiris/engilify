import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/tracks.dart';
import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  final origOnError = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.toString().contains('animation is still running')) origOnError!(d);
  };
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shot(WidgetTester tester, String trackId, int bookIndex,
      int chapter, int posMs, String name) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const durMs = 300000;
    MockStreamHandlerEventSink? sink0;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method == 'create') {
        final id = call.arguments['playerId'] as String;
        m.setMockStreamHandler(EventChannel('xyz.luan/audioplayers/events/$id'),
            MockStreamHandler.inline(onListen: (a, sink) { sink0 = sink; }));
      }
      if (call.method == 'setSourceUrl' || call.method == 'setSourceBytes') {
        Future.microtask(() {
          sink0?.success({'event': 'audio.onDuration', 'value': durMs});
          sink0?.success({'event': 'audio.onPrepared', 'value': true});
        });
        return null;
      }
      if (call.method == 'getCurrentPosition') return posMs;
      if (call.method == 'getDuration') return null;
      return null;
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final t = tracks.firstWhere((t) => t.id == trackId);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(
          host(ReaderScreen(bookIndex: bookIndex, chapter: chapter, track: t, autoPlay: true)));
      await Future<void>.delayed(const Duration(milliseconds: 700));
      sink0?.success({'event': 'audio.onPosition', 'value': posMs});
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 120));
    });
    for (var k = 0; k < 12; k++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
  }

  testWidgets('estimated chapter: paragraph band', (tester) async {
    // عادل نصحي، يوحنا ٣: مفيش توقيتات → تقدير → شريط على الفقرة
    await shot(tester, 'nosshy-JHN-3', 42, 3, 90000, 'sync-estimated');
  });

  testWidgets('real timings: verse highlight', (tester) async {
    // دراما، فيلبي ١: توقيتات حقيقية → تظليل على الآية
    await shot(tester, 'drama-PHP-1', 49, 1, 90000, 'sync-real');
  });
}
