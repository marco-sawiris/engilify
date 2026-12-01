import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test-only mocks for plugin channels that have no implementation in the
/// headless test runner. Production behaviour is untouched.
void installAudioVideoMocks() {
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  for (final channel in const [
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
  ]) {
    messenger.setMockMethodCallHandler(MethodChannel(channel), (call) async => null);
  }

  // path_provider: the app asks for a temporary directory when a track loads.
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );

  for (final channel in const [
    'xyz.luan/audioplayers.global/events',
    'xyz.luan/audioplayers/events',
  ]) {
    messenger.setMockStreamHandler(
      EventChannel(channel),
      MockStreamHandler.inline(onListen: (args, sink) {}),
    );
  }
}
