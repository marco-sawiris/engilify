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
  FlutterError.onError = (d) { if (!d.toString().contains('animation is still running')) origOnError!(d); };
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('away-from-verse bar tied to real position', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var posMs = 0;
    MockStreamHandlerEventSink? sink0;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method == 'create') {
        final id = call.arguments['playerId'] as String;
        m.setMockStreamHandler(EventChannel('xyz.luan/audioplayers/events/$id'), MockStreamHandler.inline(onListen: (a, sink) { sink0 = sink; }));
      }
      if (call.method == 'setSourceUrl' || call.method == 'setSourceBytes') {
        Future.microtask(() {
          sink0?.success({'event': 'audio.onDuration', 'value': 300000});
          sink0?.success({'event': 'audio.onPrepared', 'value': true});
        });
        return null;
      }
      if (call.method == 'getCurrentPosition') return posMs;
      return null;
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final t = tracks.firstWhere((t) => t.id == 'drama-PHP-1');
    await tester.pumpWidget(const SizedBox());
    final bar = find.textContaining('الصوت عند الآية');
    final log = <String>[];
    await tester.runAsync(() async {
      await tester.pumpWidget(host(ReaderScreen(bookIndex: 49, chapter: 1, track: t, autoPlay: true)));
      await Future<void>.delayed(const Duration(milliseconds: 800));
      posMs = 1000;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      for (var k = 0; k < 8; k++) { await tester.pump(const Duration(milliseconds: 200)); }
      log.add('start: bar=${bar.evaluate().length}');
      // سحب بعيد لتحت (برّه الآية الشغالة)
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -900));
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (var k = 0; k < 6; k++) { await tester.pump(const Duration(milliseconds: 200)); }
      log.add('away: bar=${bar.evaluate().length}');
      // رجوع بالسحب لفوق لحد ما الآية تبان
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, 900));
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (var k = 0; k < 6; k++) { await tester.pump(const Duration(milliseconds: 200)); }
      log.add('back: bar=${bar.evaluate().length}');
    });
    // ignore: avoid_print
    print('BARTEST ${log.join(' | ')}');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
  });
}
