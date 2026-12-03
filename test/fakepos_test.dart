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

  for (final emitBeforeListener in [true, false]) {
    testWidgets('fake player, duration event ${emitBeforeListener ? "during setSource (like Android)" : "after"}', (tester) async {
      final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var posMs = 0;
      const durMs = 300000;
      final ids = <String>[];
      MockStreamHandlerEventSink? sink0;
      m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
        if (call.method == 'create') {
          final id = call.arguments['playerId'] as String;
          ids.add(id);
          m.setMockStreamHandler(EventChannel('xyz.luan/audioplayers/events/$id'), MockStreamHandler.inline(onListen: (a, sink) { sink0 = sink; }));
        }
        if (call.method == 'setSourceUrl' || call.method == 'setSourceBytes') {
          Future.microtask(() {
            if (emitBeforeListener) sink0?.success({'event': 'audio.onDuration', 'value': durMs});
            sink0?.success({'event': 'audio.onPrepared', 'value': true});
            if (!emitBeforeListener) Future.delayed(const Duration(milliseconds: 300), () => sink0?.success({'event': 'audio.onDuration', 'value': durMs}));
          });
          return null;
        }
        if (call.method == 'getCurrentPosition') return posMs;
        if (call.method == 'getDuration') return null; // streamed file: duration unknown via query
        return null;
      });
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      final t = tracks.firstWhere((t) => t.id == 'drama-PHP-1');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(ReaderScreen(bookIndex: 49, chapter: 1, track: t, autoPlay: true)));
        await Future<void>.delayed(const Duration(milliseconds: 800));
        for (final p in [20000, 90000, 150000]) {
          posMs = p;
          await Future<void>.delayed(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 100));
        }
      });
      final bar = tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).first;
      final hl = tester.widgetList<RichText>(find.byType(RichText)).where((r) {
        bool has = false;
        r.text.visitChildren((s) { if (s is TextSpan && s.style?.backgroundColor != null) has = true; return true; });
        return has;
      }).length;
      // ignore: avoid_print
      print('RESULT emitBefore=$emitBeforeListener bar=${bar.value} highlightedVerses=$hl');
      for (var k = 0; k < 12; k++) { await tester.pump(const Duration(milliseconds: 250)); }
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/fakepos-${emitBeforeListener ? 'a' : 'b'}.png'));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      tester.takeException();
    });
  }
}
