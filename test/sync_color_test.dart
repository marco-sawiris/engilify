// فحص قبول: «بدون تظليل» بيطفي التلوين، وكل الآية بتتلوّن، واللون بيتحفظ.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/v3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('التلوين: بدون = مفيش لون، واللون بيلوّن الآية كلها', () {
    AppState.syncColor.value = 0xFF20C7E8;
    final on = syncGlowSpan('أ ب ج د', 0.0, const TextStyle(), 2) as TextSpan;
    // فيه سبان مسافات بين الكلمات — بنحسب الكلمات بس.
    final words = on.children!
        .whereType<TextSpan>()
        .where((w) => w.text != ' ')
        .toList();
    expect(words.length, 4);
    for (final w in words) {
      expect(w.style?.color, const Color(0xFF20C7E8), reason: 'كل كلمة متلوّنة');
    }
    // تقدّم ٠ ولا ١ مالهمش تأثير: التلوين للآية كلها.
    final on2 = syncGlowSpan('أ ب ج د', 1.0, const TextStyle(), 1) as TextSpan;
    expect(
        on2.children!
            .whereType<TextSpan>()
            .where((w) => w.text != ' ')
            .every((w) => w.style?.color != null),
        isTrue);

    AppState.syncColor.value = null;
    final off = syncGlowSpan('أ ب ج د', 0.5, const TextStyle(), 2) as TextSpan;
    expect(off.children, isNull);
    expect(off.text, 'أ ب ج د');
    expect(off.style?.color, isNull);
  });

  test('اختيار اللون بيتحفظ في التخزين', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    AppState.setSyncColor(0xFFD9B25F);
    final p = await SharedPreferences.getInstance();
    expect(p.getInt('sync_color'), 0xFFD9B25F);
    AppState.setSyncColor(null);
    expect(p.getInt('sync_color'), -1);
    expect(AppState.syncColor.value, isNull);
  });
}
