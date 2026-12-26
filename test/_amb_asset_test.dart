// تأكيد إن صوت الشورية الجديد متضمّن في حزمة الأصول (بدون build).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('shuriya asset bundled + manifest', () async {
    SharedPreferences.setMockInitialValues({});
    final d = await rootBundle.load('assets/ambient/shuriya.mp3');
    // ignore: avoid_print
    print('BYTES: ${d.lengthInBytes}');
    await AppState.init();
    final a = AppState.ambientById('shuriya');
    // ignore: avoid_print
    print('MANIFEST: asset=${a?.asset} asset8d=${a?.asset8d} label=${a?.label}');
    // ignore: avoid_print
    print('COUNT: ${AppState.ambients.length}');
    expect(d.lengthInBytes, 1921820);
    expect(a?.asset, 'assets/ambient/shuriya.mp3');
    expect(a?.asset8d, '');
  });
}
