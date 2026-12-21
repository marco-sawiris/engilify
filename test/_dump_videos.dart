import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';

void main() {
  test('dump-videos', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    final vids = AppState.backgrounds.where((b) => b.video != null).toList();
    final amb = AppState.ambients.where((a) => a.videos.isNotEmpty).toList();
    var n = 0;
    for (final a in amb) { n += a.videos.length; }
    print('AMBIENT-VIDEOS $n  BG-VIDEOS ${vids.length}  TOTAL ${n + vids.length}');
    for (final b in vids) { print('BG ${b.label}'); }
  });
}
